require "tmpdir"
require "open3"
require "shellwords"
require_relative "contract_report"

class InstallerTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  ENFORCEMENT = "contract/contract.yml"
  SYSTEM = "contract/system.yml"
  SKILL = ".agents/skills/obligated/SKILL.md"
  SHIPPED = [ENFORCEMENT, SKILL, "contract/SPEC.md", "contract/schema.json", "contract/report.schema.json"].freeze

  def setup
    @project = Dir.mktmpdir
    @script, = capture_io { load File.join(ROOT, "script/installer.rb") }
  end

  def teardown
    FileUtils.remove_entry(@project)
  end

  def install(stream: false)
    if stream
      output, status = Open3.capture2e("sh", stdin_data: @script, chdir: @project)
    else
      File.write(File.join(@project, "install.sh"), @script)
      output, status = Open3.capture2e("sh", "install.sh", chdir: @project)
    end
    assert status.success?, output
    assert_includes output, "obligated skill"
  end

  def assert_starter
    SHIPPED.each do |path|
      assert_equal File.binread(File.join(ROOT, "package", path)), File.binread(File.join(@project, path))
    end
    refute File.exist?(File.join(@project, ".agents/skills/maintain-obligated"))
    assert_empty File.binread(File.join(@project, SYSTEM))
    ids = ContractReport.new(@project).graph.scenarios.keys
    assert ids.all? { |id| id.start_with?("obligated/enforcement#") }
  end

  def test_fresh
    install
    assert_starter
    # Obligated itself must consume the exact same files as a new project.
    SHIPPED.each do |path|
      assert_equal File.binread(File.join(@project, path)), File.binread(File.join(ROOT, path)), path
    end
  end

  def test_stream
    install(stream: true)
    assert_starter
  end

  def test_repeat
    install
    files = SHIPPED + [SYSTEM, "README.md"]
    files.each do |path|
      File.write(File.join(@project, path), "owner edit to #{path}")
    end
    install
    files.each do |path|
      assert_equal "owner edit to #{path}", File.read(File.join(@project, path))
    end
  end

  def test_restore
    install
    File.delete(File.join(@project, SKILL))
    install
    assert_starter
  end

  def test_rerun
    install
    assert system("git", "init", "-q", chdir: @project)
    FileUtils.cp(File.join(ROOT, ".gitignore"), @project)
    FileUtils.mkdir_p(File.join(@project, "test"))
    %w[enforcement_test.rb contract_report.rb contract_graph.rb mappings.rb check.rb].each do |file|
      FileUtils.cp(File.join(__dir__, file), File.join(@project, "test"))
    end
    File.write(File.join(@project, SYSTEM), <<~YAML)
      id: shop
      system: Shop
      responsibility: Confirm orders.
      obligations:
        checkout:
          promise: Confirm a paid order.
          scenarios:
            paid:
              given: An order has been paid.
              when: The buyer checks its status.
              then: The status is confirmed.
    YAML
    File.write(File.join(@project, "test/run_checks.rb"), <<~'RUBY')
      require_relative "contract_report"
      require_relative "mappings"
      class ShopTest < Minitest::Test
        def test_order
          assert_equal "confirmed", File.read("status")
        end
      end

      report = ContractReport.new(Dir.pwd)
      Mappings.enforcement(report)
      report.map("shop#checkout/paid", ShopTest, :test_order)
      exit(report.run ? 0 : 1)
    RUBY

    first = run_shop("confirmed", 0)
    second = run_shop("pending", 1)
    name = "ShopTest#test_order"
    passed = first["scenarios"].fetch("shop#checkout/paid").fetch(0)
    failed = second["scenarios"].fetch("shop#checkout/paid").fetch(0)
    assert_equal first["scenarios"].keys, second["scenarios"].keys
    assert_equal [name, "passed"], passed.values_at("id", "status")
    assert_equal [name, "failed"], failed.values_at("id", "status")
    assert_includes failed["message"], "pending"
    assert_equal "fulfilled", first["verdict"]
    assert_equal "unfulfilled", second["verdict"]

    File.write(File.join(@project, "test/enforcement_test.rb"), "raise LoadError, 'suite unavailable'")
    third = run_shop("pending", 1)
    assert_equal "incomplete", third["verdict"]
    assert_includes third["error"], "suite unavailable"
    assert_equal "failed", third["scenarios"]["shop#checkout/paid"].first["status"]
    assert_equal "not_run", third["scenarios"]["obligated/enforcement#identify-promises/move-contract"].first["status"]
  end

  private

  def run_shop(status, expected_exit)
    File.write(File.join(@project, "status"), status)
    ruby = File.executable?(RbConfig.ruby) ? [RbConfig.ruby] : Shellwords.split(ENV.fetch("RUBY"))
    output, process = Open3.capture2e(*ruby, "test/check.rb", chdir: @project)
    assert_equal expected_exit, process.exitstatus, output
    JSON.parse(File.read(File.join(@project, ContractReport::PATH)))
  end
end
