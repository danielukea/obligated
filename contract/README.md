# Obligated's own contracts

[system.yml](system.yml) describes installation. It explicitly includes
[contract.yml](contract.yml) because this repository also tests the checker.
In a consuming project, start with an empty `system.yml`. Include only the
child contracts whose scenarios you want counted in product coverage.

The [installer generator](../script/installer.rb) reads `contract.yml`, the
[contract schema](schema.json), the [report schema](report.schema.json) and
the [authoring skill](../.agents/skills/obligated/SKILL.md).
After changing any of these files, run `ruby script/installer.rb > install.sh`
from the repository root and commit the updated [installer](../install.sh).

[Mappings](../test/mappings.rb) associate full scenario IDs with Minitest
test names. [The reporter](../test/contract_report.rb) receives results from
Minitest. A mapped test with no result appears as `not_run`.
