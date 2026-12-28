# Obligated

Obligated is a framework for defining and testing software contracts in any
language. You and your coding agent describe what the system must do in YAML.
A report links each example in the contract to the tests that ran and the
results they produced.

[Install](#install) · [Try the Ruby example](docs/usage.md#try-it-with-ruby-and-minitest) · [Read the report](docs/usage.md#read-the-report)

## Why Obligated?

Suppose you ask an agent to add free shipping on orders of $50 or more.
It writes the feature and tests orders above and below the threshold.
Both tests pass. A customer spends exactly $50 and still pays for shipping.

With Obligated, you can agree on the exact $50 case before the agent writes
any code. Commit that example alongside the application. It appears in every
contract report, even when no test checks it. If a later refactor drops the
test, the gap shows up again.

## Write an obligation

An **obligation** is one promise a caller can verify. A **scenario** describes
a starting condition, an action, and the result the caller should observe.
Here's the shipping rule in `contract/system.yml`.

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

The scenario has a stable ID, `shop#quote/threshold`. A **mapping** connects
that ID to a test in your existing suite, such as
`ShippingTest#test_free_at_threshold`.

| What happened | Coverage | Verdict |
| --- | --- | --- |
| The suite passes, but no test maps to the $50 case | 0/1 | `unfulfilled` |
| The new test finds a $5 shipping charge | 1/1 | `unfulfilled` |
| You fix the comparison and the test passes | 1/1 | `fulfilled` |

**Coverage** tells you which scenarios have tests. **Fulfillment** tells you
whether those checks passed across the whole contract. A failing test still
covers its scenario.

## How it works

Your **product contract** (`contract/system.yml`) defines what the system
promises. Larger projects can split it into child contracts for checkout,
payments, shipping, and other components.

The **checker has a contract too**. The [enforcement contract](contract/contract.yml)
defines how to collect results from your test runner, count coverage, and
report failures. For example, a mapped test that never runs makes the verdict
`incomplete`.

This separation lets you replace the application, tests, and checker while
keeping the agreed behavior. If you regenerate a Ruby service in Rust, you can
map a Cargo test to the same `shop#quote/threshold` ID and compare the two
reports. You can see whether both versions actually checked the $50 order.

## Install

From **your project's root**, run the following with Git, Ruby, and a POSIX shell.

```sh
src=$(mktemp -d)
git clone --depth 1 https://github.com/danielukea/obligated.git "$src"
ruby "$src/script/installer.rb" > "$src/install.sh"
sh "$src/install.sh"
```

The installer adds the [authoring skill](.agents/skills/obligated/SKILL.md),
the enforcement contract, and the [contract](contract/schema.json) and
[report](contract/report.schema.json) schemas. It creates an empty
`contract/system.yml` if you don't already have one.

## Connect your tests

Copy the shipping example into `contract/system.yml` or ask your agent to use
the `obligated` skill to draft a rule for your project. You might start with a
rule about retries or recovery.

- Retrying a payment with the same request ID never charges the customer twice.
- A worker can acknowledge a live lease after the queue restarts.

You'll need to connect your test runner once per project. Follow the
[usage guide](docs/usage.md) or give your coding agent this prompt.

> Implement the checker described in `contract/contract.yml` using our
> existing test runner. Map the scenarios in `contract/system.yml` to tests
> that verify their outcomes. Flag any missing tests. Run the full suite
> and show me the report and the command to repeat the check.

Commit the contract, tests, and mappings together. Review
`.obligated/report.json` after each run. When a promise changes, check that
the mapped assertions still express what you mean.

[How Obligated tests itself](contract/README.md)
