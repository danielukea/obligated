require "fileutils"
require "minitest"

# Minitest discovers and executes tests. Mappings only select recorded results.
class ContractReport < Minitest::AbstractReporter
  def initialize(graph, path)
    super()
    @graph = graph
    @path = path
    @mappings = graph.scenarios.transform_values { {} }
    @results = {}
  end

  def map(id, test, tags: [])
    @mappings.fetch(id)[test] = tags
  end

  def record(result)
    name = "#{result.class_name}##{result.name}"
    status = result.passed? ? "passed" : result.skipped? ? "skipped" : "failed"
    entry = { "status" => status }
    entry["message"] = result.to_s unless result.passed?
    @results[name] = entry
  end

  def report
    rows = @mappings.transform_values do |tests|
      tests.map do |name, tags|
        entry = @results.fetch(name, { "status" => "not_run" }).merge("id" => name)
        entry["tags"] = tags unless tags.empty?
        entry
      end
    end
    errors = @graph.errors.dup
    @results.each do |name, result|
      next unless result["status"] == "failed"
      errors << "Unmapped failure: #{name}" unless @mappings.any? { |_, tests| tests.key?(name) }
    end

    missing = {}
    covered = rows.count do |id, tests|
      required = @graph.scenarios.fetch(id).fetch("tags", [])
      absent = required - tests.flat_map { |test| test.fetch("tags", []) }
      missing[id] = absent unless absent.empty?
      tests.any? && absent.empty?
    end
    statuses = rows.values.flatten.map { |entry| entry["status"] }
    @verdict = if errors.any? || statuses.intersect?(%w[skipped not_run])
                 "incomplete"
               elsif covered < rows.size || statuses.include?("failed")
                 "unfulfilled"
               else
                 "fulfilled"
               end
    data = { "version" => 1, "contract" => @graph.id, "verdict" => @verdict,
             "coverage" => { "covered" => covered, "total" => rows.size }, "scenarios" => rows }
    data["error"] = errors.join("\n") if errors.any?
    data["missing_tags"] = missing if missing.any?
    error = @graph.report_schema.validate(data).first
    raise ArgumentError, error.fetch("error") if error

    FileUtils.mkdir_p(File.dirname(@path))
    File.write(@path, JSON.pretty_generate(data) + "\n")
    puts "#{@graph.id} #{covered}/#{rows.size} covered, #{@verdict}, #{@path}"
  end

  def passed?
    @verdict == "fulfilled"
  end
end
