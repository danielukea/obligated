---
name: obligated
description: Help an owner define observable product promises and set up contract enforcement with the project's native tests.
---

Use the project root three directories above this skill. Read
[the enforcement contract](../../../contract/contract.yml) first.
Use the [YAML specification](../../../contract/SPEC.md) and
[JSON Schema](../../../contract/schema.json) when writing or loading contracts.
Validate both roots and every child before measuring coverage. Follow child
paths under `contracts` relative to their declaring file. Reject unknown fields.

- Write agreed product promises and scenarios in [the project's contract](../../../contract/system.yml). Preserve existing scenario IDs when revising the wording.
- For setup, use the project's native test suite. If the project has no test stack, ask the developer to select one. Leave an empty product contract empty until the owner defines a promise.
- Check the enforcement scenarios and any agreed product scenarios. Run the checks, show the report and give the developer one command to repeat the run from the project root.
