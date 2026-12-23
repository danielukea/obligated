---
name: obligated
description: Write, revise or review observable obligations and scenarios in Obligated YAML contracts.
---

# Write obligations

Start with [the product contract](../../../contract/system.yml).
Follow [the contract schema](../../../contract/schema.json).
For a review, report findings without editing files.

## Define the promise

- Describe one observable rule in the owner's words.
- Ask the owner to resolve any ambiguity that changes the expected outcome.
- Split outcomes that can fail independently into separate obligations.
- Add a scenario for another case of the same rule.
- Put a promise that spans components in their nearest common parent.
- Link child contracts through `contracts` using paths relative to the declaring file.

## Make the scenario verifiable

- State the starting conditions in `given`.
- Name the caller's action at the public interface in `when`.
- Specify one observable result in `then`.
- Choose inputs that distinguish correct behavior from a plausible mistake.
- For a limit, include the closest allowed and rejected cases.
- For a referenced spec, name the rule the scenario uses.
- Require evidence `tags` only when the owner needs specific observations.

## Revise an existing contract

- Preserve IDs when clarifying wording.
- List affected mappings before moving or splitting a scenario.
- If the expected outcome changes, check the mapped assertions against the new outcome.
