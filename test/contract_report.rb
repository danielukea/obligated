require "fileutils"
require "minitest"
require_relative "contract_graph"

class ContractReport
  PATH = ".obligated/report.json"
  attr_reader :graph

  def initialize(root)
    @path = File.join(root, PATH)
    @graph = ContractGraph.new(root)
    @mappings = graph.scenarios.transform_values { {} }
    @suites = {}
    @loaders = {}
  end

  def require_suite(name, &loader)
    @suites[name] ||= []
    @loaders[name] = loader
  end

  def map(id, suite, method, tags: [])
    name = "#{suite}##{method}"
    @suites[suite] ||= []
    @suites[suite] |= [method.to_s]
    @mappings.fetch(id)[name] = tags
  end

  def report(results = {}, errors = [])
    rows = @mappings.transform_values do |tests|
      tests.map do |name, tags|
        entry = results.fetch(name, { "status" => "not_run" }).merge("id" => name)
        entry["tags"] = tags unless tags.empty?
        entry
      end
    end
    problems = graph.errors + errors
    mapped = rows.values.flatten.map { |entry| entry["id"] }
    results.each do |name, result|
      problems << "Unmapped failure: #{name}" if result["status"] == "failed" && !mapped.include?(name)
    end
    data = { "version" => 1, "contract" => graph.id, "scenarios" => rows }
    data["error"] = problems.join("\n") unless problems.empty?
    data.merge(summary(rows, !problems.empty?))
  end

  # Validate generated reports against the saved inputs, including external trials.
  def validate!(data)
    error = graph.report_schema.validate(data).first
    raise ArgumentError, error.fetch("error") if error
    raise ArgumentError, "wrong root contract" unless data["contract"] == graph.id
    rows = data.fetch("scenarios")
    raise ArgumentError, "scenario IDs differ" unless rows.keys.sort == graph.scenarios.keys.sort

    results = {}
    rows.each do |id, tests|
      names = tests.map { |test| test["id"] }
      raise ArgumentError, "duplicate evidence for #{id}" unless names.uniq == names
      tests.each do |test|
        name = test["id"]
        results[name] ||= test["status"]
        raise ArgumentError, "conflicting results for #{name}" if results[name] != test["status"]
      end
    end
    expected = summary(rows, data.key?("error") || !graph.errors.empty?)
    %w[coverage missing_tags verdict].each do |key|
      raise ArgumentError, "incorrect #{key}" unless data[key] == expected[key]
    end
  end

  def run(output = $stdout)
    Minitest.seed ||= 0 if Minitest.respond_to?(:seed)
    FileUtils.rm_f(@path)
    results = {}
    errors = []
    @suites.each do |name, methods|
      suite = @loaders.key?(name) ? @loaders.fetch(name).call : name
      # Include failures that would disappear if we executed only mapped tests.
      (suite.runnable_methods | methods).each do |method|
        next unless suite.public_method_defined?(method)
        result = Minitest.run_one_method(suite, method)
        status = result.passed? ? "passed" : result.skipped? ? "skipped" : "failed"
        entry = { "status" => status }
        unless result.passed?
          entry["message"] = result.to_s
          output.puts entry["message"]
        end
        results["#{name}##{method}"] = entry
      end
    rescue LoadError, SyntaxError, StandardError => e
      errors << "#{name}: #{e.message}"
    end

    data = report(results, errors)
    validate!(data)
    FileUtils.mkdir_p(File.dirname(@path))
    File.write(@path, JSON.pretty_generate(data) + "\n")
    counts = data.fetch("coverage")
    output.puts "#{graph.id} #{counts['covered']}/#{counts['total']} covered, #{data['verdict']}, #{PATH}"
    data["verdict"] == "fulfilled"
  end

  private

  def summary(rows, incomplete)
    missing = {}
    covered = 0
    failed = false
    rows.each do |id, tests|
      needed = graph.scenarios.fetch(id).fetch("tags", [])
      absent = needed - tests.flat_map { |test| test.fetch("tags", []) }
      missing[id] = absent unless absent.empty?
      covered += 1 if tests.any? && absent.empty?
      tests.each do |test|
        incomplete = true if %w[skipped not_run].include?(test["status"])
        failed = true if test["status"] == "failed"
      end
    end
    verdict = if incomplete
                "incomplete"
              elsif failed || covered < rows.size
                "unfulfilled"
              else
                "fulfilled"
              end
    data = { "coverage" => { "covered" => covered, "total" => rows.size }, "verdict" => verdict }
    data["missing_tags"] = missing unless missing.empty?
    data
  end
end
