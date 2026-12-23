require "tmpdir"
require "open3"
require "shellwords"
require_relative "contract_report"

class InstallerTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  ENFORCEMENT = "contract/contract.yml"
  SYSTEM = "contract/system.yml"
  SKILL = ".agents/skills/obligated/SKILL.md"
  SHIPPED = [ENFORCEMENT, SKILL, "contract/SPEC.md", "contract/schema.json"].freeze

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
    assert_empty File.binread(File.join(@project, SYSTEM))
    ids = ContractReport.new(@project).report[:scenarios].keys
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
    %w[enforcement_test.rb contract_report.rb].each do |file|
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
    File.write(File.join(@project, "test/check.rb"), <<~'RUBY')
      require_relative "enforcement_test"
      class ShopTest < Minitest::Test
        def test_order
          assert_equal "confirmed", File.read("status")
        end
      end

      report = ContractReport.new(Dir.pwd)
      EnforcementTest.map_checks(report)
      report.map("shop#checkout/paid", ShopTest, :test_order)
      exit(report.run ? 0 : 1)
    RUBY

    first = run_shop("confirmed", 0)
    second = run_shop("pending", 1)
    name = "ShopTest#test_order"
    assert_equal [name], first["scenarios"].fetch("shop#checkout/paid")
    assert_equal first["scenarios"], second["scenarios"]
    assert_equal "passed", first["tests"].fetch(name)["status"]
    assert_equal "failed", second["tests"].fetch(name)["status"]
    assert_includes second["tests"].fetch(name)["failure"], "pending"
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
