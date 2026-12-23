unless ARGV.empty? || ARGV == ["--validate"] || (ARGV.length == 2 && ARGV.first == "--trials")
  abort "Usage: ruby test/check.rb [--validate | --trials DIRECTORY]"
end

# Invalidate the previous invocation even if loading the checker itself fails.
unless ARGV == ["--validate"]
  begin
    File.unlink(File.expand_path("../.obligated/report.json", __dir__))
  rescue Errno::ENOENT
    # First run.
  end
end

require_relative "run_checks"
