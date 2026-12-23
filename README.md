# Obligated

Obligated helps a project owner define what a system promises and use the
project's native tests to show which scenarios those tests cover and what
they observed.

## 1. Package for other projects

The contents of [package/](package/) mirror the paths in a consuming project.

| Installed path | Purpose |
| --- | --- |
| [contract/contract.yml](package/contract/contract.yml) | Defines how the project's tests establish coverage and report fulfillment. |
| [contract/SPEC.md](package/contract/SPEC.md) | Describes the YAML format, stable IDs and how child contracts compose. |
| [contract/schema.json](package/contract/schema.json) | Validates one populated YAML document using JSON Schema Draft 2020-12. |
| [contract/report.schema.json](package/contract/report.schema.json) | Validates the versioned native evidence report. |
| [contract/system.yml](package/contract/system.yml) | Starts empty. The project owner adds the system's promises here. |
| [.agents/skills/obligated/SKILL.md](package/.agents/skills/obligated/SKILL.md) | Guides an agent through writing promises and setting up native checks. |

Build a standalone installer with `ruby script/installer.rb > install.sh`.
From the destination project root, run `sh /path/to/install.sh` or pipe
the script to `sh`. It creates missing files and leaves existing files alone.
Ask your agent to use the Obligated skill to set up enforcement.

For regeneration in a different stack, retain the project's agreed contracts
with all referenced files and the installed skill. Start with the enforcement
contract and compare the regenerated checks under the original scenario IDs.

## 2. Developing Obligated

Our [development contract](contract/system.yml) defines what Obligated itself
must deliver when a developer installs the package, sets up checks or
regenerates a project. We use the same installed skill and enforcement
contract as any other project. Only our development contract belongs to us.

Use Ruby, Minitest, Git and the `json_schemer` gem (`gem install json_schemer`).
Run `ruby test/check.rb --validate` to check the YAML definitions and their
references without running tests. Run `ruby test/check.rb` for the native suite.
The command checks both contracts, prints a summary and writes
`.obligated/report.json`. A local run skips the four checks that require
fresh agents, reports `incomplete` and exits with status 1. For a full run, follow the
[agent trial guide](contract/README.md#running-fresh-agent-trials).

## Examples

The [example systems roadmap](examples/README.md) proposes systems for testing how well Obligated contracts capture behavior and preserve it across stacks.
