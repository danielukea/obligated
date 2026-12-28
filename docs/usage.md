# Using Obligated

[Install Obligated](../README.md#install) and put the [shipping example](../README.md#write-an-obligation)
in `contract/system.yml` to follow along.

## Connect a test runner

Your project supplies the command that runs the checks. The
[enforcement contract](../contract/contract.yml) defines how that command
turns your runner's results into a report.

1. Clear the previous report before starting the checker.
2. Load `contract/system.yml` and any child contracts listed in `contracts`.
   Resolve each child relative to the file that lists it. Validate each file
   against the [contract schema](../contract/schema.json).
3. Map each scenario to the tests that check its outcome. The ID format is
   `<contract-id>#<obligation-key>/<scenario-key>`. Keep IDs stable when you
   clarify wording. Review the assertions whenever the expected behavior changes.
4. Run the full suite. Collect results directly from the runner, including
   failures outside the mappings. A mapped test with no result is `not_run`.
5. Write this run's [JSON report](../contract/report.schema.json) to `.obligated/report.json`.
   Exit zero only for a fulfilled run.

Commit your contracts, tests, and mappings. Add `/.obligated/report.json`
to your project's `.gitignore`.

## Try it with Ruby and Minitest

This example uses Ruby 3.1+ and Obligated's [reference checker](../test/check.rb).
In a fresh project with the shipping contract above, download the three
checker files for this example.

```sh
gem install minitest json_schemer
mkdir -p test
for file in check.rb contract_graph.rb contract_report.rb; do
  curl -fsSL "https://raw.githubusercontent.com/danielukea/obligated/main/test/$file" -o "test/$file"
done
```

Create `shipping.rb`.

```ruby
def shipping_cost(subtotal)
  subtotal >= 5000 ? 0 : 500
end
```

Create `test/shipping_test.rb`.

```ruby
require "minitest"
require_relative "../shipping"

class ShippingTest < Minitest::Test
  def test_free_at_threshold
    assert_equal 0, shipping_cost(5000)
  end
end
```

Create `test/mappings.rb` to link the scenario to its native test ID.

```ruby
module Mappings
  def self.register(report)
    report.map("shop#quote/threshold", "ShippingTest#test_free_at_threshold")
  end
end
```

Run the checker from your project root.

```sh
ruby test/check.rb --validate
ruby test/check.rb
cat .obligated/report.json
```

Expect `shop 1/1 covered, fulfilled`. Change `>=` to `>` in `shipping.rb` and
rerun the check. Coverage stays at 1/1, but the verdict changes to
`unfulfilled`. Look up `shop#quote/threshold` to see the assertion. Restore
`>=` to make the test pass again.

## Read the report

Coverage counts scenarios with mapped tests that supply all required evidence
tags. A scenario counts once even if several tests cover it.

| Verdict | Meaning |
| --- | --- |
| `fulfilled` | Every scenario is covered and all mapped tests passed. |
| `unfulfilled` | The run completed with an uncovered scenario or a failed mapped test. |
| `incomplete` | A required suite could not start, a spec was missing, a mapped test was skipped or absent, or an unmapped test failed. |

An empty result list means the scenario has no mapping. Check `missing_tags`
for evidence the mappings lack and `error` for problems that prevented a
complete run.
