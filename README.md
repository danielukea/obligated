# Obligated

Obligated is a contract framework for software built with coding agents.
You describe what your system must do in YAML and link each example to
a test in your project's own language.

A passing test suite can still miss a requirement. Obligated lets you review
each promise alongside its test results and see which promises have no tests.
If you rewrite the application in another language, keep the contract and
compare both implementations using the same scenario IDs.

## Install

Run these commands from **your project's root** with Git, Ruby, and a POSIX shell.

```sh
src=$(mktemp -d)
git clone --depth 1 https://github.com/danielukea/obligated.git "$src"
ruby "$src/script/installer.rb" > "$src/install.sh"
sh "$src/install.sh"
```

This adds the [authoring skill](.agents/skills/obligated/SKILL.md), the
[enforcement contract](contract/contract.yml), both schemas, and an empty
`contract/system.yml`. Reinstalling preserves your product contract.

## Write an obligation

An **obligation** is one promise a caller can verify.

- Retrying a payment with the same request ID never charges the customer twice.
- A worker can acknowledge a live lease after the queue restarts.
- Orders of $50 or more ship free.

A **scenario** makes the promise concrete. For free shipping, the interesting
case is exactly $50. Add this to an empty `contract/system.yml` or ask your
agent to draft a contract using the `obligated` skill.

```yaml
id: shop
system: Shop
responsibility: Quote shipping charges in cents.
obligations:
  quote:
    promise: Orders with a subtotal of at least 5000 cents ship free.
    scenarios:
      threshold:
        given: The order subtotal is exactly 5000 cents.
        when: The shopper requests a shipping quote.
        then: The shipping charge is zero.
```

## Connect your tests

The installer supplies the rules for checking a contract. To connect them
to your test runner, follow the [usage guide](docs/usage.md) or ask your agent
to set up the checks.

> Implement `contract/contract.yml` using our existing test runner. Map
> `shop#quote/threshold` to a test that requests a quote at 5000 cents and
> checks for zero shipping. Run the full suite and show me the report and
> the command to repeat the check.

Check `.obligated/report.json` for the result. If the shop charges for shipping
at $50, you'll see **1/1 covered, unfulfilled**. The test covered the scenario
and caught a violation.

[Reading the report](docs/usage.md#read-the-report) · [How Obligated tests itself](contract/README.md)
