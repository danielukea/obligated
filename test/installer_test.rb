require "tmpdir"
require "open3"

class InstallerTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  SKILL = ".agents/skills/obligated/SKILL.md"
  SHIPPED = [SKILL, "contract/contract.yml", "contract/schema.json", "contract/report.schema.json"]

  def setup
    @project = Dir.mktmpdir
    @script = File.binread(File.join(ROOT, "install.sh"))
  end

  def teardown
    FileUtils.remove_entry(@project)
  end

  def install(stream: false)
    command = ["sh"]
    unless stream
      File.write(File.join(@project, "install.sh"), @script)
      command << "install.sh"
    end
    output, status = Open3.capture2e(*command, stdin_data: stream ? @script : "", chdir: @project)
    assert status.success?, output
    assert_includes output, "obligated skill"
  end

  def assert_starter
    files = Dir.chdir(@project) { Dir.glob("**/*", File::FNM_DOTMATCH).select { |f| File.file?(f) } }
    assert_equal (SHIPPED + ["contract/system.yml"]).sort, (files - ["install.sh"]).sort
    SHIPPED.each do |path|
      assert_equal File.binread(File.join(ROOT, path)), File.binread(File.join(@project, path)), path
    end
    assert_empty File.binread(File.join(@project, "contract/system.yml"))
  end

  def test_installer_is_current
    generated, = capture_io { load File.join(ROOT, "script/installer.rb") }
    assert_equal generated.b, @script, "Run ruby script/installer.rb > install.sh"
  end

  def test_fresh
    install
    assert_starter
  end

  def test_stream
    install(stream: true)
    assert_starter
  end

  def test_repeat
    install
    product = File.join(@project, "contract/system.yml")
    File.write(product, "owner edits")
    install
    assert_equal "owner edits", File.read(product)
  end

  def test_restore
    install
    File.delete(File.join(@project, SKILL))
    install
    assert_starter
  end

  def test_conflict
    Dir.mkdir(File.join(@project, "contract"))
    schema = File.join(@project, "contract/schema.json")
    File.write(schema, "older schema")
    output, status = Open3.capture2e("sh", stdin_data: @script, chdir: @project)
    refute status.success?
    assert_includes output, "contract/schema.json"
    assert_equal "older schema", File.read(schema)
    assert_equal ["schema.json"], Dir.children(File.dirname(schema))
  end
end
