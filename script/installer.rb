# Emit a standalone installer that can run from a file or on stdin.
package = File.expand_path("../package", __dir__)
files = %w[contract/contract.yml contract/system.yml contract/SPEC.md contract/schema.json contract/report.schema.json .agents/skills/obligated/SKILL.md]

puts <<~'SH'
  #!/bin/sh
  set -euC
  mkdir -p contract .agents/skills/obligated
SH

files.each do |path|
  contents = File.binread(File.join(package, path))
  abort "Expected newline-terminated text in #{path}" unless contents.empty? || contents.end_with?("\n")
  delimiter = "OBLIGATED_FILE"
  delimiter += "_" while contents.lines(chomp: true).include?(delimiter)

  puts "if [ ! -e '#{path}' ] && [ ! -L '#{path}' ]; then"
  puts "  cat > '#{path}' <<'#{delimiter}'"
  print contents
  puts delimiter
  puts "fi"
end

puts "echo 'Ask your agent to use the obligated skill to set up contract enforcement.'"
