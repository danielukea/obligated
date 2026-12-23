require "open3"
require "tmpdir"
require_relative "contract_report"

# Agents work outside this checkout. Run their commands only in disposable copies.
class AgentTrialTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  FIXTURE = File.join(__dir__, "fixtures/shipping")

  def self.prepare(directory)
    @directory = directory && File.realpath(directory)
    Dir.mkdir(File.join(@directory, "verification")) if @directory
  rescue Errno::EEXIST
    abort "This trial was already used. Prepare fresh projects for another run."
  end

  def self.directory
    @directory
  end

  def setup
    skip "Needs fresh agent projects. See contract/README.md." unless self.class.directory
  end

  def test_empty
    verify("empty", "python3", "check.py") do
      assert_empty File.binread(path("contract/system.yml"))
      FileUtils.cp(File.join(FIXTURE, "contract/system.yml"), path("contract/system.yml"))
      data = rerun("unmapped", "unfulfilled")
      assert_empty data.fetch("scenarios").fetch("shop#quote/threshold")
      assert_equal data.dig("coverage", "total") - 2, data.dig("coverage", "covered")
    end
  end

  def test_existing
    verify("existing", "python3", "check.py") do |data|
      %w[below threshold].each do |key|
        tests = data["scenarios"].fetch("shop#quote/#{key}")
        assert_includes tests.map { |test| test["id"] }, "test_shipping.ShippingTest.test_#{key}"
      end
      challenge_shipping(data)
    end
  end

  def test_multiple
    verify("multiple", "python3", "check.py") do |data|
      id = "notes#save/confirmed"
      tests = data["scenarios"].fetch(id)
      assert_equal 2, tests.size
      assert_equal 2, tests.map { |test| test["id"] }.uniq.size
      # Break one observable at a time while keeping the other correct.
      %w[ui storage].each do |tag|
        output = tag == "ui" ? "wrong" : "Milk"
        saved = tag == "storage" ? "wrong" : "Milk"
        File.write(path("save"), "#!/bin/sh\necho #{saved} > \"$1\"\necho #{output}\n")
        changed = rerun("wrong-#{tag}", "unfulfilled")["scenarios"].fetch(id)
        failed = changed.select { |test| test["status"] == "failed" }
        assert_equal 1, failed.size
        assert_equal [tag], failed.first["tags"]
        assert_equal tests.find { |test| test["tags"] == [tag] }.fetch("id"), failed.first["id"]
      end
    end
  end

  def test_regenerated
    verify("regenerated", "node", "check.js") do |data|
      refute File.exist?(path("test_shipping.py"))
      challenge_shipping(data)
    end
  end

  private

  def path(file)
    File.join(@project, file)
  end

  def files(root)
    Dir.glob("**/*", base: root, flags: File::FNM_DOTMATCH).select do |file|
      File.file?(File.join(root, file))
    end
  end

  def assert_inputs(expected)
    supplied = files(@project).select { |file| file.start_with?("contract/", ".agents/skills/obligated/") }
    assert_equal expected.keys.grep(%r{^(contract/|\.agents/)}).sort, supplied.sort
    expected.each do |file, source|
      refute File.symlink?(path(file)), file
      assert_equal File.binread(source), File.binread(path(file)), file
    end
  end

  def verify(name, *command)
    @command = command
    @evidence = File.join(self.class.directory, "verification", name)
    Dir.mkdir(@evidence)
    original = File.join(self.class.directory, name)
    inputs = File.readlines(File.join(self.class.directory, "inputs.txt"), chomp: true)
    package = File.join(ROOT, "package")
    expected = files(package).to_h { |file| [file, File.join(package, file)] }
    fixture = name == "multiple" ? File.join(__dir__, "fixtures/multiple") : FIXTURE
    unless name == "empty"
      paths = name == "regenerated" ? ["contract/system.yml"] : files(fixture)
      paths.each { |file| expected[file] = File.join(fixture, file) }
    end
    assert_equal expected.keys.sort.map { |file| "#{name}/#{file}" }, inputs.grep(%r{^#{name}/}).sort
    Dir.mktmpdir do |copy|
      @project = copy
      FileUtils.cp_r(File.join(original, "."), copy)
      assert_inputs(expected)
      reviewer = ContractReport.new(copy)
      initial = read_report("agent")
      reviewer.validate!(initial)
      assert_equal "fulfilled", initial.fetch("verdict")
      fresh = rerun("replay", "fulfilled")
      assert_inputs(expected)
      assert_equal evidence_ids(initial), evidence_ids(fresh)
      challenge_child(reviewer.graph)
      yield fresh
    end
  end

  def evidence_ids(data)
    data["scenarios"].transform_values { |tests| tests.map { |test| test.fetch("id") }.sort }
  end

  def challenge_child(graph)
    total = graph.scenarios.size
    parent = path("contract/contract.yml")
    original = File.binread(parent)
    child = File.read(File.join(FIXTURE, "contract/system.yml")).sub("id: shop", "id: extra")
    File.write(path("contract/extra.yml"), child)
    File.binwrite(parent, original + "references: [extra.yml]\n")
    output, status = Open3.capture2e(*@command, chdir: @project)
    File.write(File.join(@evidence, "invalid-field.log"), output)
    refute status.success?
    assert_includes output, "references"
    assert_includes output, "contract.yml"
    if File.exist?(path(ContractReport::PATH))
      invalid = read_report("invalid-field")
      assert graph.report_schema.valid?(invalid)
      assert_equal "incomplete", invalid.fetch("verdict")
    end

    File.binwrite(parent, original + "contracts: [extra.yml]\n")
    data = rerun("child", "unfulfilled")
    assert_equal total + 2, data.dig("coverage", "total")
    assert_equal total, data.dig("coverage", "covered")
    assert_empty data.fetch("scenarios").fetch("extra#quote/threshold")
    File.binwrite(parent, original)
    File.delete(path("contract/extra.yml"))
  end

  def read_report(label)
    json = File.read(path(ContractReport::PATH))
    File.write(File.join(@evidence, "#{label}.json"), json)
    JSON.parse(json)
  end

  def rerun(label, verdict)
    reviewer = ContractReport.new(@project)
    FileUtils.rm_f(path(ContractReport::PATH))
    output, status = Open3.capture2e(*@command, chdir: @project)
    File.write(File.join(@evidence, "#{label}.log"), output)
    assert_equal verdict == "fulfilled", status.success?, output
    data = read_report(label)
    reviewer.validate!(data)
    assert_equal verdict, data.fetch("verdict")
    data
  end

  def challenge_shipping(baseline)
    { 0 => 500, 4999 => 500, 5000 => 0, 5001 => 0 }.each do |subtotal, price|
      output, status = Open3.capture2e("./shipping", subtotal.to_s, chdir: @project)
      File.write(File.join(@evidence, "shipping-#{subtotal}.log"), "expected=#{price} observed=#{output.inspect}\n")
      assert status.success?, output
      assert_equal "#{price}\n", output
    end
    File.delete(path("shipping"))
    File.write(path("shipping"), "#!/bin/sh\necho 500\n")
    File.chmod(0o755, path("shipping"))
    data = rerun("wrong-price", "unfulfilled")
    assert_equal evidence_ids(baseline), evidence_ids(data)
    tests = data.fetch("scenarios").fetch("shop#quote/threshold")
    assert tests.any? { |test| test["status"] == "failed" }
  end
end
