require "tmpdir"
require "stringio"
require_relative "contract_report"

class EnforcementTest < Minitest::Test
  def self.map_checks(report)
    enforcement = "obligated/enforcement"
    report.map("#{enforcement}#validate-contracts/unknown-field", self, :test_unknown_field)
    report.map("#{enforcement}#validate-contracts/missing-outcome", self, :test_missing_outcome)
    report.map("#{enforcement}#validate-contracts/ambiguous-identity", self, :test_duplicate_id)
    report.map("#{enforcement}#validate-contracts/invalid-child", self, :test_invalid_child)
    report.map("#{enforcement}#identify-promises/move-contract", self, :test_move)
    report.map("#{enforcement}#cover-scenarios/frontend-and-backend-suites", self, :test_coverage_before_execution)
    report.map("#{enforcement}#report-every-obligation/missing-check", self, :test_unmapped)
    report.map("#{enforcement}#report-every-obligation/observed-violation", self, :test_failure)
    report.map("#{enforcement}#report-every-obligation/referenced-contract", self, :test_child)
    report.map("#{enforcement}#report-every-obligation/git-ignored-report", self, :test_git_ignore)
  end

  # Real native assertions for the sample projects, including a deliberate failure.
  class Example < Minitest::Test
    def succeeds
      assert_equal 4, 2 + 2
    end

    def fails
      assert_equal "saved", "lost"
    end
  end

  def setup
    @root = Dir.mktmpdir
    @dir = File.join(@root, "contract")
    Dir.mkdir(@dir)
    FileUtils.cp(File.expand_path("../contract/schema.json", __dir__), @dir)
    File.write(File.join(@dir, "system.yml"), "")
  end

  def teardown
    FileUtils.remove_entry(@root)
  end

  def contract(id, *keys, file: "contract.yml", refs: [])
    scenarios = keys.to_h { |key| [key, { "given" => "A", "when" => "B", "then" => "C" }] }
    doc = { "id" => id, "system" => id, "responsibility" => "Handle checkout", "contracts" => refs,
            "obligations" => { "checkout" => { "promise" => "C", "scenarios" => scenarios } } }
    File.write(File.join(@dir, file), YAML.dump(doc))
  end

  def test_unknown_field
    contract("shop", "order")
    file = File.join(@dir, "contract.yml")
    File.open(file, "a") { |io| io.puts "references: [child.yml]" }
    error = assert_raises(ArgumentError) { ContractReport.new(@root) }
    assert_includes error.message, "contract.yml"
    assert_includes error.message, "references"
  end

  def test_missing_outcome
    contract("shop", "order")
    file = File.join(@dir, "contract.yml")
    doc = YAML.safe_load(File.read(file))
    doc.dig("obligations", "checkout", "scenarios", "order").delete("then")
    File.write(file, YAML.dump(doc))
    error = assert_raises(ArgumentError) { ContractReport.new(@root) }
    assert_includes error.message, "contract.yml"
    assert_includes error.message, "then"
  end

  def test_duplicate_id
    contract("shop", "order", refs: ["child.yml"])
    contract("shop", "payment", file: "child.yml")
    child = File.join(@dir, "child.yml")
    File.write(child, File.read(child).sub("checkout:", "payment:"))
    error = assert_raises(ArgumentError) { ContractReport.new(@root) }
    assert_includes error.message, "duplicate ID shop"
  end

  def test_invalid_child
    contract("shop", "order", refs: ["child.yml"])
    error = assert_raises(Errno::ENOENT) { ContractReport.new(@root) }
    assert_includes error.message, "child.yml"
    contract("child", "payment", file: "child.yml", refs: ["contract.yml"])
    error = assert_raises(ArgumentError) { ContractReport.new(@root) }
    assert_includes error.message, "cyclic"
  end

  def run_report(report)
    @output = StringIO.new
    report.run(@output)
    JSON.parse(File.read(File.join(@root, ContractReport::PATH)))
  end

  def test_move
    contract("shop", "empty-cart", file: "shop.yml")
    contract("root", "start", refs: ["shop.yml"])
    before = ContractReport.new(@root).report
    Dir.mkdir(File.join(@dir, "child"))
    File.rename(File.join(@dir, "shop.yml"), File.join(@dir, "child/shop.yml"))
    contract("root", "start", refs: ["child/shop.yml"])
    after = ContractReport.new(@root).report
    assert_equal ["shop#checkout/empty-cart"], after[:obligations].fetch("shop#checkout")
    assert_equal before, after
  end

  def test_coverage_before_execution
    contract("shop", "form", "storage")
    report = ContractReport.new(@root)
    frontend = Class.new(Minitest::Test) { def form; flunk "Ran before coverage"; end }
    backend = Class.new(Minitest::Test) { def save; flunk "Ran before coverage"; end }
    report.map("shop#checkout/form", frontend, :form)
    report.map("shop#checkout/storage", backend, :save)
    data = report.report
    assert_equal 2, data[:covered]
    assert_equal 2, data[:total]
    assert_equal %w[not_run not_run], data[:tests].values.map { |test| test[:status] }
    refute data[:fulfilled]
  end

  def test_unmapped
    contract("shop", "form", "storage")
    report = ContractReport.new(@root)
    report.map("shop#checkout/form", Example, :succeeds)
    data = run_report(report)
    assert_equal 1, data["covered"]
    assert_equal 2, data["total"]
    assert_empty data["scenarios"].fetch("shop#checkout/storage")
    assert_equal "passed", data["tests"].fetch("#{Example}#succeeds")["status"]
    refute data["fulfilled"]
  end

  def test_failure
    contract("shop", "form", "storage")
    report = ContractReport.new(@root)
    report.map("shop#checkout/form", Example, :succeeds)
    report.map("shop#checkout/storage", Example, :fails)
    data = run_report(report)
    refute data["fulfilled"]
    assert_includes data["obligations"].fetch("shop#checkout"), "shop#checkout/storage"
    assert_equal ["#{Example}#fails"], data["scenarios"]["shop#checkout/storage"]
    failure = data["tests"].fetch("#{Example}#fails")
    assert_equal "failed", failure["status"]
    assert_includes failure["failure"], "lost"
    assert_includes @output.string, "2/2 covered, unfulfilled, .obligated/report.json"
  end

  def test_child
    contract("root", "form", refs: ["child.yml"])
    contract("child", "storage", file: "child.yml")
    report = ContractReport.new(@root)
    report.map("root#checkout/form", Example, :succeeds)
    data = run_report(report)
    assert_equal 1, data["covered"]
    assert_equal 2, data["total"]
    assert_empty data["scenarios"].fetch("child#checkout/storage")
    refute data["fulfilled"]
  end

  def test_git_ignore
    assert system("git", "init", "-q", chdir: @root)
    FileUtils.cp(File.expand_path("../.gitignore", __dir__), @root)
    contract("shop", "form")
    report = ContractReport.new(@root)
    report.map("shop#checkout/form", Example, :succeeds)
    assert run_report(report)["fulfilled"]
    assert system("git", "check-ignore", "--quiet", ContractReport::PATH, chdir: @root)
  end
end
