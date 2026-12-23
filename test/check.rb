abort "Usage: ruby test/check.rb [--validate]" unless ARGV.empty? || ARGV == ["--validate"]
root = File.expand_path("..", __dir__)
path = File.join(root, ".obligated/report.json")
File.unlink(path) if ARGV.empty? && (File.exist?(path) || File.symlink?(path))

require_relative "contract_graph"
begin
  graph = ContractGraph.new(root)
rescue ArgumentError, SystemCallError, JSON::ParserError => e
  abort "Invalid contract: #{e.message}"
end
if ARGV == ["--validate"]
  abort graph.errors.join("\n") unless graph.errors.empty?
  puts "Valid contract definitions (#{graph.scenarios.size} scenarios)"
  exit 0
end
abort "No product scenarios defined" unless graph.id

require_relative "contract_report"
require_relative "mappings"
evidence = ContractReport.new(graph, path)
Mappings.register(evidence)
Dir[File.join(__dir__, "**/*_test.rb")].sort.each do |file|
  require file
rescue LoadError, SyntaxError, StandardError => e
  graph.errors << "#{file}: #{e.message}"
end

Minitest.extensions << "obligated"
Minitest.define_singleton_method(:plugin_obligated_init) { |_| reporter << evidence }
exit(Minitest.run ? 0 : 1)
