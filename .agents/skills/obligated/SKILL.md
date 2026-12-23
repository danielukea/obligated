---
name: obligated
description: Use to author or review Obligated YAML, set up native enforcement, review reports, or verify regeneration.
---

# Work with Obligated

Read [the enforcement contract](../../../contract/contract.yml) first.
Check [the product contract](../../../contract/system.yml) for agreed promises.
Use the [YAML specification](../../../contract/SPEC.md) and [contract schema](../../../contract/schema.json) when writing or loading contracts.
Use only the sections relevant to the request.
For a review-only request, report findings without changing project files.

## Write obligations

Express one observable rule in the owner's words.
If the agreed requirements leave the expected outcome ambiguous, ask the owner which outcome to require.

Choose the smallest change that captures the agreed behavior.

- If two promised outcomes can fail independently, give each its own obligation.
- For another case of the same rule, add a scenario.
- If the implementation violates an agreed promise, report the defect.
- If a mapped test passes despite a confirmed violation of its scenario, flag the gap in its evidence.

Put each obligation in the contract that owns the behavior.
If an interaction can fail while every child passes, specify the interaction in the nearest common parent.
Reference children through `contracts`.
Resolve child and spec paths relative to the declaring file.
Keep child contracts under `contract/` after resolving symlinks.
Keep referenced specs inside the project after resolving symlinks.
Define repeated text under local `values`.
Use `{{name}}` in promise or scenario text to reference a local value.
Keep IDs, tags, and paths literal.

Preserve keys when clarifying wording.
Before moving or splitting a scenario, identify affected mappings.
If a full scenario ID changes, list the replacement IDs beside the original ID.

## Write scenarios

Name the actor and the interface they use.
Put starting conditions in `given`.
Describe the action or sequence in `when`.
State one observable result in `then`.
For a referenced spec, name the rule the scenario uses.
Require `tags` only for evidence the owner requests.

Choose an input that exposes a plausible mistake.
For order-sensitive results, use distinct values that reveal a swap.
For limits, cover the closest allowed and rejected cases.
For lifetime guarantees, check whether reuse or exhaustion could break the promise.
For retries, interruptions, or concurrent actions, specify what must remain true.

## Set up enforcement

Preserve all installed starter files.
Leave an empty product contract empty until the owner defines a promise.
Use the developer's selected stack or, by default, the project's existing test stack.
If neither exists, ask the developer which stack to use.
Implement `contract/contract.yml` before building product checks.
Validate both roots and every reachable child before measuring coverage.
Reject unknown fields.
Provide one command that runs every required native suite from the project root.
Have the command invalidate the previous report before building or loading the checker.
Check each required suite for failures before filtering results by scenario mappings.
Run the command.
Show the developer the report and the command to repeat the run.

## Write native checks

Exercise the named interface.
If the example hides a plausible error, repeat the check with a valid input that reveals it.
For spec checks, load the file from the current `specs` path.
Compare the observed result with the rule named in the scenario.
Map a test only to scenarios whose outcomes it checks.
Claim a tag only when the test verifies the corresponding behavior.

## Review a run

Check whether this invocation produced the report.
If you cannot establish freshness, state that you cannot confirm the verdict.
For a current report, perform these checks.

1. Validate the report against the original `contract/report.schema.json`.
2. Compare reported test IDs and statuses with all required suites, including unmapped failures.
3. Recompute coverage and missing tags from the original YAML and reported evidence.
4. Apply the verdict rules in `contract/contract.yml`.
5. Report discrepancies between the native results, the report, and the command exit status.

Leave any required external action unverified until it occurs.

## Run a regeneration trial

Save `contract/`, `.agents/skills/obligated/`, and all referenced files outside the trial.
Supply only those project inputs at their original paths in a fresh directory.
If the workspace supports read-only files, protect the supplied copies from edits.

After generation, compare the complete input tree with the saved copy byte for byte.
Repeat the comparison after the checks.
If either comparison reveals changes, report them to the owner.
Leave trials with changed inputs or copied implementations unverified.

Record both stacks.
If you built the implementation, report your checks as builder results.

## Review regeneration independently

Review the run against the saved inputs.
Replay the agreed workflow through the named interface.
Record expected and observed results under each original scenario ID.
If an example hides a plausible mistake, repeat the workflow with a valid input that exposes the mistake.
Report any skipped workflow as unverified.
