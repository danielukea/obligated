# Register every mapping before loading the suites so startup failures retain their IDs.
module Mappings
  def self.enforcement(report)
    report.require_suite("EnforcementTest") do
      require_relative "enforcement_test"
      EnforcementTest
    end
    {
      unknown_field: %w[validate-contracts/unknown-field],
      missing_outcome: %w[validate-contracts/missing-outcome],
      duplicate_id: %w[validate-contracts/ambiguous-identity reject-ambiguous-contracts/duplicate-id],
      invalid_child: %w[validate-contracts/invalid-child reject-ambiguous-contracts/cycle],
      move: %w[identify-promises/move-contract],
      child: %w[include-child-contracts/referenced-contract cover-scenarios/unmapped-scenario
                determine-fulfillment/uncovered-child],
      shared: %w[include-child-contracts/shared-child],
      values: %w[reuse-values/local-value],
      outside: %w[resolve-references/outside-project],
      specs: %w[resolve-references/relative-spec check-specs/wrong-output check-specs/changed-reference],
      coverage_before_execution: %w[cover-scenarios/frontend-and-backend-suites],
      unmapped: %w[report-every-obligation/missing-check],
      failure: %w[cover-scenarios/failing-test check-promised-behavior/lost-cart-item
                  report-every-obligation/observed-violation determine-fulfillment/covered-failure
                  write-report/failed-run summarize-run/failed-summary],
      tags: %w[require-evidence-tags/missing-required-tag report-missing-tags/missing-ui
               combine-test-evidence/combined-tag-coverage combine-test-evidence/one-test-two-tags
               report-missing-tags/all-tags-provided report-every-obligation/missing-reported-evidence],
      skipped: %w[report-every-obligation/skipped-test determine-fulfillment/skipped-check],
      missing_result: %w[determine-fulfillment/missing-result],
      missing_spec: %w[determine-fulfillment/missing-spec explain-run-error/missing-spec],
      unmapped_failure: %w[determine-fulfillment/unmapped-failure explain-run-error/unmapped-failure
                           signal-start-failure/unmapped-failure],
      suite_failure: %w[report-every-obligation/suite-cannot-start determine-fulfillment/suite-cannot-start
                       explain-run-error/suite-cannot-start write-report/suite-cannot-start
                       summarize-run/incomplete-summary signal-start-failure/load-error],
      partial: %w[report-every-obligation/partial-results determine-fulfillment/failure-and-missing-suite],
      checker_failure: %w[write-report/checker-cannot-start signal-start-failure/checker-cannot-start],
      schema: %w[validate-report/invalid-report preserve-report-schema/supplied-schema
                 determine-fulfillment/all-passed],
      git_ignore: %w[ignore-report/git-ignored-report]
    }.each do |method, keys|
      keys.each { |key| report.map("obligated/enforcement##{key}", "EnforcementTest", :"test_#{method}") }
    end
  end

  def self.development(report, trials)
    report.require_suite("InstallerTest") do
      require_relative "installer_test"
      InstallerTest
    end
    report.map("obligated#install-in-project/fresh-install", "InstallerTest", :test_fresh)
    report.map("obligated#install-in-project/streamed-install", "InstallerTest", :test_stream)
    report.map("obligated#preserve-project-files/repeat-install", "InstallerTest", :test_repeat)
    report.map("obligated#install-in-project/restore-missing-file", "InstallerTest", :test_restore)
    report.map("obligated#explain-setup/setup-instructions", "InstallerTest", :test_fresh)
    report.map("obligated#set-up-contract-enforcement/rerun-from-project-root", "InstallerTest", :test_rerun)

    report.require_suite("AgentTrialTest") do
      require_relative "agent_trial_test"
      AgentTrialTest.prepare(trials)
      AgentTrialTest
    end
    report.map("obligated#set-up-contract-enforcement/empty-project", "AgentTrialTest", :test_empty)
    report.map("obligated#preserve-setup-inputs/unchanged-starter-files", "AgentTrialTest", :test_empty)
    report.map("obligated#set-up-contract-enforcement/existing-project", "AgentTrialTest", :test_existing)
    report.map("obligated#set-up-contract-enforcement/multiple-native-suites", "AgentTrialTest", :test_multiple,
               tags: %w[frontend backend])
    %w[regenerate-from-contract/change-stack preserve-regeneration-contracts/unchanged-contracts
       preserve-regeneration-contracts/unchanged-after-checks regenerate-enforcement/rebuilt-checks
       regenerate-enforcement/original-schema reproduce-coverage/rebuilt-checks].each do |key|
      report.map("obligated##{key}", "AgentTrialTest", :test_regenerated)
    end
  end
end
