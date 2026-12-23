# Obligated

Write down what a caller can rely on. Connect each example to a native test so
you can see which promises have evidence and what happened on the last run.

## Start with one obligation

Build the standalone installer in this checkout with
`ruby script/installer.rb > install.sh`. From your project root, run
`sh /path/to/install.sh`. The installer preserves your product contract.
It stops if an existing framework file differs from the shipped copy.

Ask your agent to use the [Obligated skill](.agents/skills/obligated/SKILL.md)
to write a promise in `contract/system.yml`. For example, a shipping calculator
might start with this contract.

```yaml
id: shop
system: Shop
responsibility: Quote shipping charges in cents.
obligations:
  quote:
    promise: Orders of at least 5000 cents qualify for free shipping.
    scenarios:
      threshold:
        given: An order subtotal of exactly 5000 cents.
        when: The shopper requests a shipping quote.
        then: The shipping charge is zero.
```

## Connect your tests

The installer supplies contracts, schemas and the skill. To run checks, ask
your agent to implement [contract/contract.yml](contract/contract.yml) with
your existing test runner. Map `shop#quote/threshold` to a test that actually
requests a quote at 5000 cents. Keep the normal suite running, including tests
without mappings. Ignore `.obligated/report.json` in Git.

An unmapped scenario gives **0/1 covered**. If its test runs and fails,
the result is **1/1 covered, unfulfilled**. When you change a promise, review
the assertion too. A stable ID alone cannot tell you whether the test still
checks the right outcome.

## Develop Obligated

Install Ruby 3.1+, Minitest and `json_schemer`. Run `ruby test/check.rb --validate`
to check the definitions or `ruby test/check.rb` to run the suite and write the
[report](contract/report.schema.json). See [our contracts](contract/README.md)
for how this repository uses its own checker.
