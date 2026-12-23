require_relative "enforcement_test"
require_relative "installer_test"
require_relative "agent_trial_test"

unless ARGV.empty? || ARGV == ["--validate"] || (ARGV.length == 2 && ARGV.first == "--trials")
  abort "Usage: ruby test/check.rb [--validate | --trials DIRECTORY]"
end

root = File.expand_path("..", __dir__)
begin
  report = ContractReport.new(root)
rescue ArgumentError, SystemCallError, JSON::ParserError => e
  FileUtils.rm_f(File.join(root, ContractReport::PATH)) unless ARGV == ["--validate"]
  abort "Invalid contract: #{e.message}"
end
if ARGV == ["--validate"]
  puts "Valid contract definitions (#{report.report[:total]} scenarios)"
  exit 0
end
EnforcementTest.map_checks(report)

report.map("obligated#install-in-project/fresh-install", InstallerTest, :test_fresh)
report.map("obligated#install-in-project/streamed-install", InstallerTest, :test_stream)
report.map("obligated#install-in-project/repeat-install", InstallerTest, :test_repeat)
report.map("obligated#install-in-project/restore-missing-file", InstallerTest, :test_restore)

report.map("obligated#set-up-contract-enforcement/rerun-from-project-root", InstallerTest, :test_rerun)
AgentTrialTest.register(report, ARGV[1])

exit(report.run ? 0 : 1)
