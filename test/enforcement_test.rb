require "tmpdir"
require "stringio"
require "open3"
require "shellwords"
require_relative "contract_report"

class EnforcementTest < Minitest::Test
  # The fixture methods run only when a sample project maps them.
  class Example < Minitest::Test
    def succeeds
      assert_equal 4, 2 + 2
    end

    def skipped
      skip "Unavailable"
    end
  end

  def setup
    @root = Dir.mktmpdir
    @dir = File.join(@root, "contract")
    Dir.mkdir(@dir)
    %w[schema.json report.schema.json].each do |file|
      FileUtils.cp(File.expand_path("../contract/#{file}", __dir__), @dir)
    end
    File.write(File.join(@dir, "system.yml"), "")
  end

  def teardown
    FileUtils.remove_entry(@root)
  end

  def contract(id, *keys, file: "contract.yml", refs: [], **options)
    scenarios = keys.to_h { |key| [key, { "given" => "A", "when" => "B", "then" => "C" }] }
    doc = { "id" => id, "system" => id, "responsibility" => "Handle checkout", "contracts" => refs,
            "obligations" => { "checkout" => { "promise" => "C", "scenarios" => scenarios } } }
    doc.merge!(options.transform_keys(&:to_s))
    yield doc["obligations"]["checkout"] if block_given?
    File.write(File.join(@dir, file), YAML.dump(doc))
  end

  def test_unknown_field
    contract("shop", "order")
    file = File.join(@dir, "contract.yml")
    File.open(file, "a") { |io| io.puts "references: [child.yml]" }
    error = assert_raises(ArgumentError) { ContractReport.new(@root) }
    assert_includes error.message, "contract.yml"
    assert_includes error.message, "references"
    contract("shop", "order") { |ob| ob["tags"] = ["ui"] }
    assert_raises(ArgumentError) { ContractGraph.new(@root) }
    contract("shop", "order") { |ob| ob["scenarios"]["order"]["tags"] = %w[ui ui] }
    assert_raises(ArgumentError) { ContractGraph.new(@root) }
    contract("shop", "order")
    File.open(file, "a") { |io| io.puts "id: other" }
    assert_raises(ArgumentError) { ContractGraph.new(@root) }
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
    contract("shop", "save", refs: ["/absolute.yml"])
    assert_raises(ArgumentError) { ContractGraph.new(@root) }
  end

  def run_report(report)
    @output = StringIO.new
    @success = report.run(@output)
    JSON.parse(File.read(File.join(@root, ContractReport::PATH)))
  end

  def test_move
    contract("shop", "empty-cart", file: "shop.yml")
    contract("root", "start", refs: ["shop.yml"])
    before = ContractReport.new(@root).graph
    Dir.mkdir(File.join(@dir, "child"))
    File.rename(File.join(@dir, "shop.yml"), File.join(@dir, "child/shop.yml"))
    contract("root", "start", refs: ["child/shop.yml"])
    after = ContractReport.new(@root).graph
    assert_includes after.obligations, "shop#checkout"
    assert_includes after.scenarios, "shop#checkout/empty-cart"
    assert_equal before.scenarios, after.scenarios
  end

  def test_child
    contract("root", "form", refs: ["child.yml"])
    contract("child", "storage", file: "child.yml")
    report = ContractReport.new(@root)
    report.map("root#checkout/form", Example, :succeeds)
    data = run_report(report)
    assert_equal({ "covered" => 1, "total" => 2 }, data["coverage"])
    assert_empty data["scenarios"].fetch("child#checkout/storage")
    assert_equal "unfulfilled", data["verdict"]
  end

  def test_shared
    contract("shop", "start", refs: %w[orders.yml returns.yml])
    %w[orders returns].each { |id| contract(id, "save", file: "#{id}.yml", refs: ["stock.yml"]) }
    contract("stock", "read", file: "stock.yml")
    report = ContractReport.new(@root)
    report.map("stock#checkout/read", Example, :succeeds)
    assert_equal({ "covered" => 1, "total" => 4 }, report.report["coverage"])
  end

  def test_values
    contract("root", "read", refs: ["child.yml"], values: { "x" => "first" }) do |ob|
      ob["promise"] = "{{x}}"
    end
    contract("child", "read", file: "child.yml", values: { "x" => "{{literal}}" }) do |ob|
      ob["scenarios"]["read"]["then"] = "{{x}}"
    end
    graph = ContractGraph.new(@root)
    assert_equal "first", graph.obligations["root#checkout"]["promise"]
    assert_equal "{{literal}}", graph.scenarios["child#checkout/read"]["then"]
    contract("root", "read") { |ob| ob["promise"] = "{{unknown}}" }
    assert_raises(ArgumentError) { ContractGraph.new(@root) }
  end

  def test_outside
    File.symlink(__FILE__, File.join(@dir, "escape"))
    contract("shop", "read") { |ob| ob["specs"] = ["escape"] }
    assert_raises(ArgumentError) { ContractGraph.new(@root) }
    contract("shop", "read", refs: ["escape"])
    assert_raises(ArgumentError) { ContractGraph.new(@root) }
  end

  def test_specs
    %w[title byline].each do |key|
      File.write(File.join(@root, "#{key}.json"), JSON.generate("required" => [key]))
    end
    reader = Class.new(Minitest::Test) do
      def fetch
        { "title" => "Book" }
      end
      def check_response
        rule = JSON.parse(File.read(self.class.spec))
        assert JSONSchemer.schema(rule).valid?(fetch), "missing #{rule.fetch('required').first}"
      end
      class << self
        attr_accessor :spec
      end
    end
    %w[title byline].each do |key|
      contract("shop", "read") { |ob| ob["specs"] = ["../#{key}.json"] }
      report = ContractReport.new(@root)
      reader.spec = report.graph.obligations.fetch("shop#checkout").fetch("specs").fetch(0)
      assert_equal File.join(@root, "#{key}.json"), reader.spec
      report.map("shop#checkout/read", reader, :check_response)
      result = run_report(report)["scenarios"]["shop#checkout/read"].first
      assert_equal(key == "title" ? "passed" : "failed", result["status"])
      assert_includes result["message"], "byline" if key == "byline"
    end
  end

  def test_coverage_before_execution
    contract("shop", "form", "storage")
    report = ContractReport.new(@root)
    frontend = Class.new(Minitest::Test) { def form; flunk "Ran before coverage"; end }
    backend = Class.new(Minitest::Test) { def save; flunk "Ran before coverage"; end }
    report.map("shop#checkout/form", frontend, :form)
    report.map("shop#checkout/storage", backend, :save)
    data = report.report
    assert_equal({ "covered" => 2, "total" => 2 }, data["coverage"])
    assert_equal %w[not_run not_run], data["scenarios"].values.flatten.map { |t| t["status"] }
    assert_equal "incomplete", data["verdict"]
  end

  def test_unmapped
    contract("shop", "form", "storage")
    report = ContractReport.new(@root)
    report.map("shop#checkout/form", Example, :succeeds)
    data = run_report(report)
    assert_equal({ "covered" => 1, "total" => 2 }, data["coverage"])
    assert_empty data["scenarios"].fetch("shop#checkout/storage")
    assert_equal "passed", data["scenarios"]["shop#checkout/form"].first["status"]
    assert_equal "unfulfilled", data["verdict"]
  end

  def test_failure
    contract("shop", "form", "storage")
    store = File.join(@root, "cart.json")
    File.write(store, JSON.generate(["apple"]))
    suite = Class.new(Minitest::Test) do
      define_method(:reopen) { assert_equal ["apple"], JSON.parse(File.read(store)) }
    end
    report = ContractReport.new(@root)
    report.map("shop#checkout/form", Example, :succeeds)
    report.map("shop#checkout/storage", suite, :reopen)
    assert_equal "fulfilled", run_report(report)["verdict"]
    File.write(store, JSON.generate([]))
    File.delete(File.join(@root, ContractReport::PATH))
    data = run_report(report)
    assert_equal "unfulfilled", data["verdict"]
    assert_equal({ "covered" => 2, "total" => 2 }, data["coverage"])
    failure = data["scenarios"].fetch("shop#checkout/storage").first
    assert_equal "#{suite}#reopen", failure["id"]
    assert_equal "failed", failure["status"]
    assert_includes failure["message"], "apple"
    assert_includes failure["message"], "[]"
    assert_includes @output.string, "shop 2/2 covered, unfulfilled, .obligated/report.json"
  end

  def test_tags
    contract("shop", "save") { |ob| ob["scenarios"]["save"]["tags"] = %w[ui storage] }
    id = "shop#checkout/save"
    report = ContractReport.new(@root)
    report.map(id, Example, :succeeds, tags: %w[UI storage])
    data = run_report(report)
    assert_equal 0, data["coverage"]["covered"]
    assert_equal({ id => ["ui"] }, data["missing_tags"])
    frontend = Class.new(Minitest::Test) { def succeeds; assert true; end }
    report.map(id, frontend, :succeeds, tags: ["ui"])
    data = run_report(report)
    assert_equal 1, data["coverage"]["covered"]
    assert_equal 2, data["scenarios"][id].map { |t| t["id"] }.uniq.size
    refute data.key?("missing_tags")
    data["scenarios"][id].each { |t| t.delete("tags") }
    assert_raises(ArgumentError) { report.validate!(data) }
    solo = ContractReport.new(@root)
    solo.map(id, Example, :succeeds, tags: %w[ui storage])
    assert_equal 1, run_report(solo)["coverage"]["covered"]
  end

  def test_skipped
    contract("shop", "save")
    report = ContractReport.new(@root)
    report.map("shop#checkout/save", Example, :succeeds)
    report.map("shop#checkout/save", Example, :skipped)
    data = run_report(report)
    assert_equal %w[passed skipped], data["scenarios"]["shop#checkout/save"].map { |t| t["status"] }
    assert_equal "incomplete", data["verdict"]
  end

  def test_missing_result
    contract("shop", "save")
    suite = Class.new(Minitest::Test) { def save; assert true; end }
    report = ContractReport.new(@root)
    report.map("shop#checkout/save", suite, :save)
    assert_equal "fulfilled", run_report(report)["verdict"]
    suite.send(:remove_method, :save)
    data = run_report(report)
    assert_equal "incomplete", data["verdict"]
    assert_equal "not_run", data["scenarios"]["shop#checkout/save"].first["status"]
  end

  def test_missing_spec
    contract("shop", "save") { |ob| ob["specs"] = ["../db/structure.sql"] }
    data = run_report(ContractReport.new(@root))
    assert_equal "incomplete", data["verdict"]
    assert_includes data["error"], "../db/structure.sql"
  end

  def test_unmapped_failure
    contract("shop", "save")
    suite = Class.new(Minitest::Test) do
      def test_save; flunk "write failed"; end
      def test_read; assert true; end
    end
    report = ContractReport.new(@root)
    report.map("shop#checkout/save", suite, :test_read)
    data = run_report(report)
    refute @success
    assert_equal "incomplete", data["verdict"]
    assert_includes data["error"], "#{suite}#test_save"
    assert_equal ["passed"], data["scenarios"]["shop#checkout/save"].map { |t| t["status"] }
  end

  def test_suite_failure
    contract("shop", "save")
    first = ContractReport.new(@root)
    first.map("shop#checkout/save", Example, :succeeds)
    assert_equal "fulfilled", run_report(first)["verdict"]
    report = ContractReport.new(@root)
    report.map("shop#checkout/save", "Broken", :save)
    report.require_suite("Broken") { raise LoadError, "configuration unavailable" }
    report.map("shop#checkout/save", "Broken", :reopen)
    data = run_report(report)
    refute @success
    assert_equal "incomplete", data["verdict"]
    assert_includes data["error"], "Broken: configuration unavailable"
    assert_equal %w[not_run not_run], data["scenarios"]["shop#checkout/save"].map { |t| t["status"] }
    assert_includes @output.string, "incomplete"
  end

  def test_partial
    contract("shop", "save")
    backend = Class.new(Minitest::Test) { def save; flunk "write failed"; end }
    report = ContractReport.new(@root)
    report.map("shop#checkout/save", backend, :save)
    report.require_suite("Broken") { raise LoadError, "configuration unavailable" }
    report.map("shop#checkout/save", "Broken", :reopen)
    data = run_report(report)
    assert_equal "incomplete", data["verdict"]
    assert_equal %w[failed not_run], data["scenarios"]["shop#checkout/save"].map { |t| t["status"] }
  end

  def test_checker_failure
    FileUtils.mkdir_p(File.join(@root, ".obligated"))
    dir = File.join(@root, "test")
    Dir.mkdir(dir)
    FileUtils.cp(File.join(__dir__, "check.rb"), dir)
    File.write(File.join(dir, "run_checks.rb"), "raise 'broken checker'")
    path = File.join(@root, ContractReport::PATH)
    File.write(path, JSON.generate("verdict" => "fulfilled"))
    ruby = File.executable?(RbConfig.ruby) ? [RbConfig.ruby] : Shellwords.split(ENV.fetch("RUBY"))
    output, status = Open3.capture2e(*ruby, "test/check.rb", chdir: @root)
    refute status.success?
    assert_includes output, "broken checker"
    refute File.exist?(path)
  end

  def test_schema
    contract("shop", "save")
    schema = File.join(@dir, "report.schema.json")
    before = File.binread(schema)
    report = ContractReport.new(@root)
    report.map("shop#checkout/save", Example, :succeeds)
    data = run_report(report)
    assert_equal "fulfilled", data["verdict"]
    assert_equal before, File.binread(schema)
    assert_equal "shop", data["contract"]
    assert_raises(ArgumentError) { report.validate!(data.merge("contract" => "other")) }
    assert_raises(ArgumentError) { report.validate!(data.merge("coverage" => { "covered" => 2, "total" => 2 })) }
    data["scenarios"]["shop#checkout/save"].first["status"] = "skipped"
    refute report.graph.report_schema.valid?(data)
  end

  def test_git_ignore
    assert system("git", "init", "-q", chdir: @root)
    FileUtils.cp(File.expand_path("../.gitignore", __dir__), @root)
    contract("shop", "form")
    report = ContractReport.new(@root)
    report.map("shop#checkout/form", Example, :succeeds)
    assert_equal "fulfilled", run_report(report)["verdict"]
    assert system("git", "check-ignore", "--quiet", ContractReport::PATH, chdir: @root)
  end
end
