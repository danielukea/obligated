require "json"
require "json_schemer"
require "yaml"

# Both installed roots share a single inventory, including shared children.
class ContractGraph
  attr_reader :id, :obligations, :scenarios, :errors, :report_schema

  def initialize(root)
    @root = File.realpath(root)
    @directory = resolve(@root, "contract", @root)
    @schema = schema("schema.json")
    @report_schema = schema("report.schema.json")
    @files = {}
    @ids = {}
    @obligations = {}
    @scenarios = {}
    @errors = []
    enforcement = load_contract("contract.yml")
    @id = load_contract("system.yml", allow_empty: true) || enforcement
  end

  private

  def resolve(dir, name, boundary)
    path = File.realpath(File.join(dir, name))
    unless path.start_with?(boundary + File::SEPARATOR)
      raise ArgumentError, "#{name}: outside #{boundary}"
    end
    path
  end

  def schema(name)
    JSONSchemer.schema(JSON.parse(File.read(resolve(@directory, name, @directory))))
  end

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

  def load_contract(name, dir = @directory, allow_empty: false)
    path = resolve(dir, name, @directory)
    raise ArgumentError, "#{path}: cyclic contract reference" if @files[path] == :loading
    return @files[path] if @files.key?(path)

    source = File.read(path, encoding: "UTF-8")
    return if allow_empty && source.strip.empty?
    raise ArgumentError, "#{path}: empty contract" if source.strip.empty?

    doc = parse_contract(source, path)
    id = doc.fetch("id")
    raise ArgumentError, "#{path}: duplicate ID #{id} also in #{@ids[id]}" if @ids.key?(id)

    @files[path] = :loading
    @ids[id] = path
    values = doc.fetch("values", {})
    doc.fetch("obligations").each do |key, obligation|
      oid = "#{id}##{key}"
      obligation["promise"] = expand(obligation["promise"], values, path)
      obligation["specs"] = obligation.fetch("specs", []).filter_map do |spec|
        target = resolve(File.dirname(path), spec, @root)
        raise ArgumentError, "#{path}: expected a spec file at #{spec}" unless File.file?(target)
        target
      rescue Errno::ENOENT
        @errors << "#{path}: missing spec #{spec}"
        nil
      end
      @obligations[oid] = obligation
      obligation.fetch("scenarios").each do |key, scenario|
        %w[given when then].each { |field| scenario[field] = expand(scenario[field], values, path) }
        @scenarios["#{oid}/#{key}"] = scenario
      end
    end
    doc.fetch("contracts", []).each { |child| load_contract(child, File.dirname(path)) }
    @files[path] = id
  end

  def expand(text, values, path)
    text.gsub(/\{\{([^{}]*)\}\}/) do
      key = Regexp.last_match(1).strip
      values.fetch(key) { raise ArgumentError, "#{path}: unknown value #{key}" }
    end
  end
end
