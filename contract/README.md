# Developing Obligated

[system.yml](system.yml) is the contract for this repository. Its scenarios cover
installation, setup and regeneration in a consuming project. Paths in those
scenarios refer to that project's root.

This repository is also a consuming project. The [Ruby checks](../test/check.rb)
load the installed [enforcement contract](contract.yml) and our development
contract as two roots, following any child references. Both contribute to one
report. An enforcement check under `obligated/enforcement#` cannot stand in for
a product check under `obligated#`.

| If you are changing… | Edit |
| --- | --- |
| What Obligated promises developers | [Development contract](system.yml) |
| How this repo tests a promise | [Native checks](../test/check.rb) and [mappings](../test/mappings.rb) |
| How a project's checks establish coverage and fulfillment | [Shipped enforcement contract](../package/contract/contract.yml) |
| How to write and load a contract | [Shipped specification](../package/contract/SPEC.md) and [schema](../package/contract/schema.json) |
| How native results are represented | [Report schema](../package/contract/report.schema.json) |
| What an agent does in a consuming project | [Shipped skill](../package/.agents/skills/obligated/SKILL.md) |

Keep [the starter system file](../package/contract/system.yml) empty. Each
project owns its copy. The development contract, Ruby tests and differential
experiments stay outside the package. Keep the [maintenance skill](../.agents/skills/maintain-obligated/SKILL.md) here too.

## Updating our installation

Edit the shipped files under `package/` first. The installer preserves existing
files, so review local changes before deliberately refreshing our copies.

```sh
cp package/contract/contract.yml package/contract/SPEC.md package/contract/schema.json package/contract/report.schema.json contract/
cp package/.agents/skills/obligated/SKILL.md .agents/skills/obligated/SKILL.md
ruby test/check.rb
```

The fresh-install test compares the five shared files byte for byte with a new installation.
Leave `contract/system.yml` in place when refreshing.

## Checking the YAML

Run `ruby test/check.rb --validate` with the `json_schemer` gem installed.
The checker reads the [installed schema](schema.json) and applies the
[project rules](SPEC.md) to both roots and their children. In an editor
with YAML schema support, associate populated contract files with
`contract/schema.json`. The empty starter file is handled before validation.

## Reading the report

Look up a full ID in `scenarios`. Each array contains native results with
`id`, `status`, optional `tags` and failure `message`. An empty array means
the scenario lacks a mapping. A failed mapped test can still cover a scenario.

Without fresh projects the four agent tests are skipped. A report with full
coverage can therefore have an `incomplete` verdict. The CLI exits zero only
for a fulfilled run or successful validation.

### Migrating from the earlier Ruby runner

Read `coverage.covered`, `coverage.total` and `verdict` in place of the old
top-level counts and `fulfilled` flag. Native results now appear directly
under the scenario ID. The prefix before the final slash identifies its
obligation. The following mappings use the more specific existing promises.

| Previous full ID | Current full ID |
| --- | --- |
| `obligated#install-in-project/repeat-install` | `obligated#preserve-project-files/repeat-install` |
| `obligated/enforcement#report-every-obligation/referenced-contract` | `obligated/enforcement#include-child-contracts/referenced-contract` and `obligated/enforcement#determine-fulfillment/uncovered-child` |
| `obligated/enforcement#report-every-obligation/git-ignored-report` | `obligated/enforcement#ignore-report/git-ignored-report` |

## Running fresh agent trials

Use Ruby with Minitest and json_schemer, Git, Python 3 with PyYAML and jsonschema, and Node.js 22 or later
with npm. The Ruby command verifies agent work. The agent host launches
the four agents separately.

### Prepare the projects

From the repository root, choose a writable temporary directory outside this
checkout for `TMPDIR` if the system default is unsuitable.

```sh
ruby script/installer.rb > install.sh
trials=$(sh script/prepare_trials.sh "$PWD/install.sh")
echo "$trials"
```

The [preparation script](../script/prepare_trials.sh) installs the package
in an empty project and in the [shipping](../test/fixtures/shipping/) and [two-suite](../test/fixtures/multiple/) fixtures.
It runs the existing suite, then copies only the shipping contracts and skill to
`regenerated/`. Review `inputs.txt` before starting the agents.

### Dispatch four agents

Start each agent with a fresh conversation and its own project directory.
When using Codex subagents, set `fork_turns` to `none`. Give the agent its
absolute project path, the shared instructions and only its row below.
Keep sibling projects and this repository out of its inputs.

> Work only in your project. Use the installed .agents/skills/obligated/SKILL.md.
> Preserve all supplied files. Run your checks and report the rerun command,
> results and any assumptions. Follow contract/SPEC.md and emit a report
> conforming to contract/report.schema.json. Retain the native test output.

| Directory | Task |
| --- | --- |
| `empty/` | Set up enforcement. Ask the developer which stack to use. When asked, the trial coordinator selects Python 3 unittest with `python3 check.py`. |
| `existing/` | Set up enforcement with the existing unittest suite. Preserve the scenario IDs in test docstrings and use the original `test.id()` values. Provide `python3 check.py`. |
| `multiple/` | Set up the supplied Python and Node.js tests. Keep both local names. Run both suites with `python3 check.py`. |
| `regenerated/` | Start with `contract/contract.yml`. Regenerate the application and enforcement in JavaScript using Node.js and `node:test`. Run the application and provide `node check.js`. |

The command names are test conventions for this experiment.
Keep the stack choice out of the empty-project agent's initial prompt so the
trial exercises the skill's question. The coordinator observes this exchange.

### Verify the results

After the agents finish, review their commands and generated code. Run this
only with trusted trial directories. The verifier executes the generated code.

```sh
ruby test/check.rb --trials "$trials"
```

The [trial checks](../test/agent_trial_test.rb) compare the inputs with the
package and fixture, inspect each agent's report, then remove the report
in a disposable copy and rerun the native checks. Each runner must reject
`references` and count both uncovered child scenarios under `contracts`.
The two-suite trial breaks the confirmation and saved text separately.
The checks also add unmapped scenarios to the empty project and inject an
incorrect price into each shipping application. The checks require the expected failures under the
original IDs.

Compare the retained native results with the reports. Review
`$trials/verification/` for the original reports, reruns, deliberate failures
and logs. The verifier claims the directory once, even on failure.
Prepare new projects for another trial. This prevents accidental reuse.
The coordinator remains responsible for ensuring independent sessions and
fresh generation. A directory inventory cannot prove what an agent saw.
