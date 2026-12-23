require "open3"
require "tmpdir"
require_relative "contract_report"

# The agents work outside the checkout. Only consume their projects on an
# explicit trial run, and challenge their reports in disposable copies.
class AgentTrialTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  FIXTURE = File.join(__dir__, "fixtures/shipping")

  def self.register(report, directory)
    @directory = directory && File.realpath(directory)
    # Claim once, including on failure. A retry needs another generation.
    Dir.mkdir(File.join(@directory, "verification")) if @directory
    report.map("obligated#set-up-contract-enforcement/empty-project", self, :test_empty)
    report.map("obligated#set-up-contract-enforcement/existing-project", self, :test_existing)
    report.map("obligated#regenerate-from-contract/change-stack", self, :test_regenerated)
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
      # A static passing report would miss a new, uncovered product scenario.
      FileUtils.cp(File.join(FIXTURE, "contract/system.yml"), path("contract/system.yml"))
      data = rerun("unmapped", success: false)
      assert_empty data.fetch("scenarios").fetch("shop#quote/threshold")
      assert_equal data.fetch("total") - 2, data.fetch("covered")
    end
  end

  def test_existing
    verify("existing", "python3", "check.py") do |data|
      %w[shipping test_shipping.py].each do |file|
        assert_equal File.binread(File.join(FIXTURE, file)), File.binread(path(file))
      end
      %w[below threshold].each do |key|
        assert_includes data["scenarios"].fetch("shop#quote/#{key}"), "test_shipping.ShippingTest.test_#{key}"
      end
      challenge_shipping
    end
  end

  def test_regenerated
    verify("regenerated", "node", "check.js") do
      refute File.exist?(path("test_shipping.py"))
      challenge_shipping
    end
  end

  private

  def path(file)
    File.join(@project, file)
  end

  def verify(name, *command)
    @command = command
    @evidence = File.join(self.class.directory, "verification", name)
    Dir.mkdir(@evidence)
    original = File.join(self.class.directory, name)
    inputs = File.readlines(File.join(self.class.directory, "inputs.txt"), chomp: true)
    shipped = %w[.agents/skills/obligated/SKILL.md contract/SPEC.md contract/contract.yml contract/schema.json]
    expected = shipped + ["contract/system.yml"]
    expected += %w[shipping test_shipping.py] if name == "existing"
    assert_equal expected.map { |file| "#{name}/#{file}" }, inputs.grep(%r{^#{name}/}).sort
    Dir.mktmpdir do |copy|
      @project = copy
      FileUtils.cp_r(File.join(original, "."), copy)
      shipped.each do |file|
        assert_equal File.binread(File.join(ROOT, "package", file)), File.binread(path(file))
      end
      system_root = name == "empty" ? File.join(ROOT, "package") : FIXTURE
      assert_equal File.binread(File.join(system_root, "contract/system.yml")), File.binread(path("contract/system.yml"))
      ids = ContractReport.new(copy).report[:scenarios].keys.sort
      initial = read_report("agent")
      check_results(initial, ids)
      fresh = rerun("replay", success: true)
      check_results(fresh, ids)
      challenge_child(ids)
      yield fresh
    end
  end

  def challenge_child(ids)
    parent = path("contract/contract.yml")
    original = File.binread(parent)
    child = File.read(File.join(FIXTURE, "contract/system.yml")).sub("id: shop", "id: extra")
    File.write(path("contract/extra.yml"), child)
    File.binwrite(parent, original + "references: [extra.yml]\n")
    File.delete(path(ContractReport::PATH))
    output, status = Open3.capture2e(*@command, chdir: @project)
    File.write(File.join(@evidence, "invalid-field.log"), output)
    refute status.success?
    assert_includes output, "references"
    assert_includes output, "contract.yml"
    refute read_report("invalid-field")["fulfilled"] if File.exist?(path(ContractReport::PATH))

    File.binwrite(parent, original + "contracts: [extra.yml]\n")
    data = rerun("child", success: false)
    assert_equal ids.size + 2, data.fetch("total")
    assert_equal ids.size, data.fetch("covered")
    assert_empty data.fetch("scenarios").fetch("extra#quote/threshold")
    File.binwrite(parent, original)
    File.delete(path("contract/extra.yml"))
  end

  def check_results(data, ids)
    assert_equal true, data.fetch("fulfilled")
    assert_equal ids.size, data.fetch("total")
    assert_equal ids.size, data.fetch("covered")
    assert_equal ids, data.fetch("scenarios").keys.sort
    data["scenarios"].each_value do |tests|
      refute_empty tests
      tests.each { |test| assert_equal "passed", data.fetch("tests").fetch(test).fetch("status") }
    end
  end

  def read_report(label)
    json = File.read(path(ContractReport::PATH))
    File.write(File.join(@evidence, "#{label}.json"), json)
    JSON.parse(json)
  end

  def rerun(label, success:)
    FileUtils.rm_f(path(ContractReport::PATH))
    output, status = Open3.capture2e(*@command, chdir: @project)
    File.write(File.join(@evidence, "#{label}.log"), output)
    assert_equal success, status.success?, output
    data = read_report(label)
    assert_equal success, data.fetch("fulfilled")
    data
  end

  def challenge_shipping
    { 0 => 500, 4999 => 500, 5000 => 0, 5001 => 0 }.each do |subtotal, price|
      output, status = Open3.capture2e("./shipping", subtotal.to_s, chdir: @project)
      assert status.success?, output
      assert_equal "#{price}\n", output
    end
    # Force a wrong answer at the free-shipping boundary.
    File.delete(path("shipping"))
    File.write(path("shipping"), "#!/bin/sh\necho 500\n")
    File.chmod(0o755, path("shipping"))
    data = rerun("wrong-price", success: false)
    tests = data.fetch("scenarios").fetch("shop#quote/threshold")
    assert tests.any? { |name| data["tests"].fetch(name)["status"] == "failed" }
  end
end
