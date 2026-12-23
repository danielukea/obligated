module Mappings
  def self.register(report)
    {
      fresh: "install-in-project/fresh-install",
      stream: "install-in-project/streamed-install",
      restore: "install-in-project/restore-missing-file",
      repeat: "preserve-project-files/repeat-install",
      conflict: "reject-mixed-install/older-schema"
    }.each { |method, key| report.map("obligated##{key}", "InstallerTest#test_#{method}") }

    {
      unknown_field: %w[validate-contracts/unknown-field],
      duplicate_key: %w[validate-contracts/duplicate-key],
      duplicate_id: %w[reject-ambiguous-contracts/duplicate-id],
      cycle: %w[reject-ambiguous-contracts/cycle],
      move: %w[identify-promises/move-contract],
      child: %w[include-child-contracts/referenced-contract cover-scenarios/unmapped-scenario
                report-every-obligation/missing-check determine-fulfillment/uncovered-child],
      shared: %w[include-child-contracts/shared-child],
      empty: %w[include-child-contracts/empty-product],
      values: %w[reuse-values/local-value],
      outside: %w[resolve-references/outside-project resolve-references/outside-contract],
      specs: %w[check-specs/changed-reference],
      threshold: %w[cover-scenarios/failing-test report-every-obligation/observed-violation
                    determine-fulfillment/all-passed determine-fulfillment/covered-failure],
      tags: %w[cover-scenarios/missing-tag cover-scenarios/combined-tags report-missing-tags/missing-ui],
      skipped: %w[determine-fulfillment/skipped-check],
      helper: %w[report-every-obligation/undiscovered-method determine-fulfillment/missing-result],
      missing_spec: %w[determine-fulfillment/missing-spec],
      unmapped_failure: %w[determine-fulfillment/unmapped-failure signal-start-failure/unmapped-failure],
      suite_failure: %w[determine-fulfillment/suite-cannot-start],
      checker_failure: %w[write-report/checker-cannot-start]
    }.each do |method, keys|
      keys.each { |key| report.map("obligated/enforcement##{key}", "EnforcementTest#test_#{method}") }
    end
  end
end
