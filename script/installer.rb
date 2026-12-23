# Embed the canonical files in a standalone script that also works on stdin.
puts <<~'SH'
  #!/bin/sh
  set -euC
  file() {
    if [ -e "$1" ] || [ -L "$1" ]; then
      if [ -L "$1" ] || [ ! -f "$1" ] || ! cmp -s "$1" -; then
        echo "Existing $1 differs. Review it before installing." >&2
        exit 1
      fi
    elif [ "$phase" = install ]; then
      cat > "$1"
    fi
  }
  for phase in check install; do
    if [ "$phase" = install ]; then
      mkdir -p contract .agents/skills/obligated
    fi
SH

%w[contract/contract.yml contract/schema.json contract/report.schema.json .agents/skills/obligated/SKILL.md].each do |path|
  contents = File.binread(File.expand_path("../#{path}", __dir__))
  abort "Expected newline-terminated text in #{path}" unless contents.end_with?("\n")
  delimiter = "OBLIGATED_FILE"
  delimiter += "_" while contents.lines(chomp: true).include?(delimiter)
  puts "  file '#{path}' <<'#{delimiter}'"
  print contents
  puts delimiter
end

puts <<~'SH'
  done
  if [ ! -e contract/system.yml ] && [ ! -L contract/system.yml ]; then
    : > contract/system.yml
  fi
  echo 'Ask your agent to use the obligated skill to write your first obligation in contract/system.yml.'
SH
