require_relative "contract_report"

root = File.expand_path("..", __dir__)
begin
  report = ContractReport.new(root)
rescue ArgumentError, SystemCallError, JSON::ParserError => e
  abort "Invalid contract: #{e.message}"
end
if ARGV == ["--validate"]
  abort report.graph.errors.join("\n") unless report.graph.errors.empty?
  puts "Valid contract definitions (#{report.graph.scenarios.size} scenarios)"
  exit 0
end

require_relative "mappings"
Mappings.enforcement(report)
Mappings.development(report, ARGV[1])

exit(report.run ? 0 : 1)
