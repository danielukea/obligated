require "tmpdir"
require "open3"
require "fileutils"
require_relative "contract_graph"

class EnforcementTest < Minitest::Test
  ID = "shop#quote/threshold"

  def setup
    @root = Dir.mktmpdir
    @dir = File.join(@root, "contract")
    Dir.mkdir(@dir)
    %w[contract.yml schema.json report.schema.json].each do |file|
      FileUtils.cp(File.expand_path("../contract/#{file}", __dir__), @dir)
    end
    @test = File.join(@root, "test")
    Dir.mkdir(@test)
    %w[check.rb contract_report.rb contract_graph.rb].each { |file| FileUtils.cp(File.join(__dir__, file), @test) }
    @path = File.join(@root, ".obligated/report.json")
    contract
  end

  def teardown
    FileUtils.remove_entry(@root)
  end

  def contract(id = "shop", file: "system.yml", **options)
    scenario = { "given" => "A 5000 cent subtotal", "when" => "The shopper requests shipping", "then" => "Shipping is free" }
    rule = { "promise" => "Shipping is free from 5000 cents", "scenarios" => { "threshold" => scenario } }
    yield rule, scenario if block_given?
    doc = { "id" => id, "system" => id, "responsibility" => "Quote shipping", "obligations" => { "quote" => rule } }
    File.write(File.join(@dir, file), YAML.dump(doc.merge(options.transform_keys(&:to_s))))
  end

  def graph
    ContractGraph.new(@root)
  end

  def suite(body, mappings = { "test_quote" => [] })
    File.write(File.join(@test, "shop_test.rb"), "class ShopTest < Minitest::Test\n#{body}\nend\n")
    File.write(File.join(@test, "mappings.rb"), <<~RUBY)
      module Mappings
        def self.register(report)
          #{mappings.inspect}.each { |name, tags| report.map("#{ID}", "ShopTest#" + name, tags: tags) }
        end
      end
    RUBY
  end

  def write_shipping(comparison = "<")
    File.write(File.join(@root, "shipping.rb"), <<~RUBY)
      def shipping(cents)
        cents #{comparison} 5000 ? 500 : 0
      end
    RUBY
  end

  def shipping
    write_shipping
    suite <<~RUBY
      require_relative "../shipping"
      def test_quote
        assert_equal 0, shipping(5000)
      end
    RUBY
  end

  def command(success)
    output, status = Open3.capture2e(RbConfig.ruby, "test/check.rb", chdir: @root)
    assert_equal success, status.success?, output
    output
  end

  def check(verdict)
    output = command(verdict == "fulfilled")
    data = JSON.parse(File.read(@path))
    assert_equal verdict, data["verdict"], output
    assert graph.report_schema.valid?(data)
    data
  end

  def test_unknown_field
    contract(references: ["child.yml"])
    error = assert_raises(ArgumentError) { graph }
    assert_includes error.message, "system.yml"
    assert_includes error.message, "references"
    contract { |_, scenario| scenario.delete("then") }
    assert_raises(ArgumentError) { graph }
    contract { |_, scenario| scenario["tags"] = %w[ui ui] }
    assert_raises(ArgumentError) { graph }
  end

  def test_duplicate_key
    File.open(File.join(@dir, "system.yml"), "a") { |f| f.puts "      threshold: {}" }
    error = assert_raises(ArgumentError) { graph }
    assert_includes error.message, "duplicate key threshold"
  end

  def test_duplicate_id
    contract(contracts: ["child.yml"])
    contract(file: "child.yml")
    error = assert_raises(ArgumentError) { graph }
    assert_includes error.message, "duplicate ID shop"
  end

  def test_cycle
    contract(contracts: ["child.yml"])
    assert_raises(Errno::ENOENT) { graph }
    contract("child", file: "child.yml", contracts: ["system.yml"])
    error = assert_raises(ArgumentError) { graph }
    assert_includes error.message, "cyclic"
  end

  def test_move
    contract("parent", contracts: ["shop.yml"])
    contract(file: "shop.yml")
    before = graph.scenarios
    Dir.mkdir(File.join(@dir, "child"))
    File.rename(File.join(@dir, "shop.yml"), File.join(@dir, "child/shop.yml"))
    contract("parent", contracts: ["child/shop.yml"])
    assert_includes graph.scenarios, ID
    assert_equal before, graph.scenarios
  end

  def test_child
    contract(contracts: ["child.yml"])
    contract("child", file: "child.yml")
    shipping
    data = check("unfulfilled")
    assert_equal({ "covered" => 1, "total" => 2 }, data["coverage"])
    assert_equal ["child#quote/threshold", ID], data["scenarios"].keys.sort
    assert_empty data["scenarios"]["child#quote/threshold"]
  end

  def test_shared
    contract(contracts: %w[orders.yml returns.yml])
    %w[orders returns].each { |id| contract(id, file: "#{id}.yml", contracts: ["stock.yml"]) }
    contract("stock", file: "stock.yml")
    assert_equal 4, graph.scenarios.size
    assert_includes graph.scenarios, "stock#quote/threshold"
  end

  def test_empty
    File.write(File.join(@dir, "system.yml"), "")
    assert_includes command(false), "No product scenarios"
    refute File.exist?(@path)
  end

  def test_values
    contract(contracts: ["child.yml"], values: { "x" => "first" }) { |_, s| s["then"] = "{{x}}" }
    contract("child", file: "child.yml", values: { "x" => "{{literal}}" }) { |_, s| s["then"] = "{{x}}" }
    assert_equal "first", graph.scenarios[ID]["then"]
    assert_equal "{{literal}}", graph.scenarios["child#quote/threshold"]["then"]
    contract { |ob| ob["promise"] = "{{unknown}}" }
    assert_raises(ArgumentError) { graph }
  end

  def test_outside
    File.symlink(__FILE__, File.join(@dir, "escape"))
    contract { |ob| ob["specs"] = ["escape"] }
    assert_includes assert_raises(ArgumentError) { graph }.message, "outside"
    contract(contracts: ["escape"])
    assert_includes assert_raises(ArgumentError) { graph }.message, "outside"
  end

  def test_specs
    write_shipping
    suite <<~RUBY
      require_relative "../shipping"
      def test_quote
        spec = ContractGraph.new(Dir.pwd).obligations.fetch("shop#quote").fetch("specs").first
        required = JSON.parse(File.read(spec)).fetch("required")
        response = { "cost" => shipping(5000) }
        required.each { |field| assert response.key?(field), "missing " + field }
      end
    RUBY
    File.write(File.join(@root, "base.json"), JSON.generate("required" => ["cost"]))
    File.write(File.join(@root, "strict.json"), JSON.generate("required" => %w[cost currency]))
    contract { |ob| ob["specs"] = ["../base.json"] }
    check("fulfilled")
    contract { |ob| ob["specs"] = ["../strict.json"] }
    data = check("unfulfilled")
    assert_includes data["scenarios"][ID].first["message"], "missing currency"
  end

  def test_threshold
    shipping
    data = check("fulfilled")
    assert_equal "shop", data["contract"]
    assert_equal({ "covered" => 1, "total" => 1 }, data["coverage"])
    write_shipping("<=")
    failed = check("unfulfilled")
    assert_equal data["coverage"], failed["coverage"]
    result = failed["scenarios"].fetch(ID).first
    assert_equal ["ShopTest#test_quote", "failed"], result.values_at("id", "status")
    assert_includes result["message"], "Expected: 0"
    assert_includes result["message"], "Actual: 500"
  end

  def test_tags
    contract { |_, scenario| scenario["tags"] = %w[ui storage] }
    write_shipping
    File.write(File.join(@root, "quote.rb"), <<~RUBY)
      require_relative "shipping"
      def quote(subtotal)
        cost = shipping(subtotal)
        File.write("last-quote", cost.to_s)
        cost.zero? ? "Free shipping" : cost.to_s
      end
    RUBY
    body = <<~RUBY
      require_relative "../quote"
      def test_display
        assert_equal "Free shipping", quote(5000)
      end
      def test_saved
        quote(5000)
        assert_equal "0", File.read("last-quote")
      end
    RUBY
    suite(body, "test_display" => ["UI"], "test_saved" => ["storage"])
    data = check("unfulfilled")
    assert_equal 0, data["coverage"]["covered"]
    assert_equal({ ID => ["ui"] }, data["missing_tags"])
    suite(body, "test_display" => ["ui"], "test_saved" => ["storage"])
    data = check("fulfilled")
    assert_equal 1, data["coverage"]["covered"]
    assert_equal %w[storage ui], data["scenarios"][ID].flat_map { |test| test["tags"] }.sort
    refute data.key?("missing_tags")
  end

  def test_skipped
    suite("def test_quote; skip; end")
    assert_equal "skipped", check("incomplete")["scenarios"][ID].first["status"]
  end

  def test_helper
    suite("", "name" => [])
    result = check("incomplete")["scenarios"][ID].first
    assert_equal ["ShopTest#name", "not_run"], result.values_at("id", "status")
  end

  def test_missing_spec
    contract { |ob| ob["specs"] = ["../missing.json"] }
    shipping
    assert_includes check("incomplete")["error"], "../missing.json"
  end

  def test_unmapped_failure
    shipping
    File.write(File.join(@test, "other_test.rb"), <<~RUBY)
      class OtherTest < Minitest::Test
        def test_save
          flunk "write failed"
        end
      end
    RUBY
    data = check("incomplete")
    assert_includes data["error"], "OtherTest#test_save"
    assert_equal ["passed"], data["scenarios"][ID].map { |t| t["status"] }
  end

  def test_suite_failure
    suite("raise LoadError, 'configuration unavailable'")
    data = check("incomplete")
    assert_includes data["error"], "configuration unavailable"
    assert_equal "not_run", data["scenarios"][ID].first["status"]
  end

  def test_checker_failure
    shipping
    check("fulfilled")
    File.write(File.join(@test, "contract_report.rb"), "raise 'broken checker'")
    assert_includes command(false), "broken checker"
    refute File.exist?(@path)
  end
end
