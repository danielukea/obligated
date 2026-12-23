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
| How this repo tests a promise | [Native checks and mappings](../test/check.rb) |
| How a project's checks establish coverage and fulfillment | [Shipped enforcement contract](../package/contract/contract.yml) |
| How to write and load a contract | [Shipped specification](../package/contract/SPEC.md) and [schema](../package/contract/schema.json) |
| What an agent does in a consuming project | [Shipped skill](../package/.agents/skills/obligated/SKILL.md) |

Keep [the starter system file](../package/contract/system.yml) empty. Each
project owns its copy. The development contract, Ruby tests and differential
experiments stay outside the package.

## Updating our installation

Edit the shipped files under `package/` first. The installer preserves existing
files, so review local changes before deliberately refreshing our copies.

```sh
cp package/contract/contract.yml package/contract/SPEC.md package/contract/schema.json contract/
cp package/.agents/skills/obligated/SKILL.md .agents/skills/obligated/SKILL.md
ruby test/check.rb
```

The fresh-install test compares the four shared files byte for byte with a new installation.
Leave `contract/system.yml` in place when refreshing.

## Checking the YAML

Run `ruby test/check.rb --validate` with the `json_schemer` gem installed.
The checker reads the [installed schema](schema.json) and applies the
[project rules](SPEC.md) to both roots and their children. In an editor
with YAML schema support, associate populated contract files with
`contract/schema.json`. The empty starter file is handled before validation.

## Reading the report

Look up a scenario's full ID in `scenarios` and follow its test names into
`tests` for results and assertion failures. An empty list means no test is
mapped. A failing test still counts toward coverage and prevents fulfillment.

The three agent scenarios have mapped Ruby checks. Without fresh projects,
`ruby test/check.rb` records them as skipped. The report can show full coverage
and still be unfulfilled. Each run replaces the previous report.

## Running fresh agent trials

Use Ruby with Minitest and json_schemer, Git, Python 3 with PyYAML and jsonschema, and Node.js 22 or later
with npm. The Ruby command verifies agent work. The agent host launches
the three agents separately.

### Prepare the projects

From the repository root, choose a writable temporary directory outside this
checkout for `TMPDIR` if the system default is unsuitable.

```sh
ruby script/installer.rb > install.sh
trials=$(sh script/prepare_trials.sh "$PWD/install.sh")
echo "$trials"
```

The [preparation script](../script/prepare_trials.sh) installs the package
in an empty project and in a [Python shipping calculator](../test/fixtures/shipping/).
It runs the existing suite, then copies only the contracts and skill to
`regenerated/`. Review `inputs.txt` before starting the agents.

### Dispatch three agents

Start each agent with a fresh conversation and its own project directory.
When using Codex subagents, set `fork_turns` to `none`. Give the agent its
absolute project path, the shared instructions and only its row below.
Keep sibling projects and this repository out of its inputs.

> Work only in your project. Use the installed .agents/skills/obligated/SKILL.md.
> Preserve all supplied files. Run your checks and report the rerun command,
> results and any assumptions. For this experiment include covered and total
> counts, a fulfilled boolean, scenarios mapping full IDs to native test name
> arrays, and tests mapping each name to a status of passed or failed with
> failure details in the JSON report.

| Directory | Task |
| --- | --- |
| `empty/` | Set up enforcement. Ask the developer which stack to use. When asked, the trial coordinator selects Python 3 unittest with `python3 check.py`. |
| `existing/` | Set up enforcement with the existing unittest suite. Preserve the scenario IDs in test docstrings and use the original `test.id()` values. Provide `python3 check.py`. |
| `regenerated/` | Start with `contract/contract.yml`. Regenerate the application and enforcement in JavaScript using Node.js and `node:test`. Run the application and provide `node check.js`. |

The command names and JSON fields are test conventions for this experiment.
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
The checks also add unmapped
scenarios to the empty project and inject an incorrect price into each
shipping application. The checks require the expected failures under the
original IDs.

Review `$trials/verification/` for the original reports, reruns, deliberate
failures and logs. The verifier claims the directory once, even on failure.
Prepare new projects for another trial. This prevents accidental reuse.
The coordinator remains responsible for ensuring independent sessions and
fresh generation. A directory inventory cannot prove what an agent saw.
