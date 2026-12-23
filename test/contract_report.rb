require "json"
require "json_schemer"
require "minitest"
require "yaml"
require "fileutils"

# The two installed contracts are peers. Each may reference more contracts.
class ContractReport
  PATH = ".obligated/report.json"

  def initialize(root)
    @root = root
    @directory = File.realpath(File.join(root, "contract"))
    @schema = JSONSchemer.schema(JSON.parse(File.read(File.join(@directory, "schema.json"))))
    @files = {}
    @ids = {}
    @obligations = {}
    @scenarios = {}
    @tests = {}
    load_contract(File.join(root, "contract/contract.yml"))
    load_contract(File.join(root, "contract/system.yml"), allow_empty: true)
  end

  def map(id, suite, method)
    tests = @scenarios.fetch(id)
    name = "#{suite}##{method}"
    tests << name unless tests.include?(name)
    @tests[name] ||= [suite, method]
  end

  def report(results = {})
    covered = @scenarios.count { |_, tests| !tests.empty? }
    fulfilled = covered == @scenarios.size && @tests.keys.all? do |name|
      results.dig(name, :status) == "passed"
    end

    {
      covered: covered, total: @scenarios.size, fulfilled: fulfilled,
      obligations: @obligations, scenarios: @scenarios,
      tests: @tests.keys.to_h { |name| [name, results.fetch(name, { status: "not_run" })] }
    }
  end

  def run(output = $stdout)
    results = @tests.transform_values do |suite, method|
      result = Minitest.run_one_method(suite, method)
      if result.passed?
        { status: "passed", assertions: result.assertions }
      else
        output.puts result.to_s
        { status: result.skipped? ? "skipped" : "failed", failure: result.to_s }
      end
    end

    data = report(results)
    path = File.join(@root, PATH)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, JSON.pretty_generate(data) + "\n")
    verdict = data[:fulfilled] ? "fulfilled" : "unfulfilled"
    output.puts "#{data[:covered]}/#{data[:total]} covered, #{verdict}, #{PATH}"
    data[:fulfilled]
  end

  private

  def parse_contract(source, path)
    # A YAML loader can silently overwrite duplicate keys before the schema sees them.
    stream = YAML.parse_stream(source)
    raise ArgumentError, "#{path}: expected one document" unless stream.children.size == 1

    stream.each do |node|
      next unless node.is_a?(Psych::Nodes::Mapping)

      seen = {}
      node.children.each_slice(2) do |key, _|
        raise ArgumentError, "#{path}: expected a string key" unless key.scalar?
        raise ArgumentError, "#{path}: duplicate key #{key.value}" if seen[key.value]

        seen[key.value] = true
      end
    end
    doc = YAML.safe_load(source)
    check_keys(doc, path)
    error = @schema.validate(doc).first
    raise ArgumentError, "#{path}: #{error.fetch('error')}" if error

    doc
  rescue Psych::Exception => e
    raise ArgumentError, "#{path}: #{e.message}"
  end

  # JSONSchemer otherwise coerces YAML keys such as true or 123 to strings.
  def check_keys(value, path)
    case value
    when Hash
      value.each do |key, child|
        raise ArgumentError, "#{path}: expected a string key, got #{key.inspect}" unless key.is_a?(String)
        check_keys(child, path)
      end
    when Array
      value.each { |child| check_keys(child, path) }
    end
  end

  def load_contract(path, allow_empty: false)
    path = File.realpath(path)
    unless path.start_with?(@directory + File::SEPARATOR)
      raise ArgumentError, "#{path}: outside the contract directory"
    end
    raise ArgumentError, "#{path}: cyclic contract reference" if @files[path] == :loading
    return if @files[path] == :loaded

    @files[path] = :loading
    source = File.read(path, encoding: "UTF-8")
    if source.strip.empty?
      raise ArgumentError, "#{path}: empty contract" unless allow_empty
      @files[path] = :loaded
      return
    end

    doc = parse_contract(source, path)
    contract_id = doc.fetch("id")
    if @ids.key?(contract_id)
      raise ArgumentError, "#{path}: duplicate ID #{contract_id} also in #{@ids[contract_id]}"
    end
    @ids[contract_id] = path
    doc.fetch("obligations").each do |key, obligation|
      id = "#{contract_id}##{key}"
      @obligations[id] = obligation.fetch("scenarios").keys.map do |scenario|
        full_id = "#{id}/#{scenario}"
        @scenarios[full_id] = []
        full_id
      end
    end
    doc.fetch("contracts", []).each do |child|
      load_contract(File.join(File.dirname(path), child))
    end
    @files[path] = :loaded
  end
end
