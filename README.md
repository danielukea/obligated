# Obligated

Obligated is a framework for defining and testing software contracts in any
language. It borrows the idea of a contract from
[Impatient Programming (IMP)](https://impatientprogramming.org/rules/).
A contract is a set of promises backed by executable checks.

You and your coding agent describe what the system must do in YAML.
A report links each example in the contract to the tests that ran and the
results they produced.

[Install](#install) · [Try the Ruby example](docs/usage.md#try-it-with-ruby-and-minitest) · [Schema examples](#schema-examples) · [Read the report](docs/usage.md#read-the-report)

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

**Coverage** counts scenarios with at least one mapped test and all required
tags. A failing test still counts toward coverage. **Fulfillment** requires
a complete run with full coverage and passing checks.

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

Run this from your project's root.

```sh
curl -fsSL https://raw.githubusercontent.com/danielukea/obligated/main/install.sh | sh
```

The [standalone installer](install.sh) adds the [authoring skill](.agents/skills/obligated/SKILL.md),
the enforcement contract, and the [contract](contract/schema.json) and
[report](contract/report.schema.json) schemas. It creates `contract/system.yml`
only if it's missing. You can also download and inspect the script before
running `sh install.sh`.

## Connect your tests

Copy the [shipping example](#write-an-obligation) into `contract/system.yml`
or ask your agent to use the `obligated` skill to draft a rule for your
project. You might start with a rule about retries or recovery.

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

## Schema examples

The examples below show every field in the [contract schema](contract/schema.json)
and the [report schema](contract/report.schema.json). They extend the shipping
example with a rate table and in-store pickup.

<details>
<summary>Contract files with all optional fields</summary>

Replace the short example in `contract/system.yml` with this one.

```yaml
id: shop
system: Shop
responsibility: Quote order charges in cents.
values:
  request: The shopper requests a standard shipping quote.
contracts: [pickup.yml]
obligations:
  quote:
    promise: The standard shipping charge matches the rate for the order subtotal.
    specs: [../rates.json]
    scenarios:
      threshold:
        given: The order subtotal equals free_from_cents (5000 cents).
        when: "{{request}}"
        then: The shipping charge is zero.
        tags: [api, checkout]
      below:
        given: The order subtotal is one cent below free_from_cents.
        when: "{{request}}"
        then: The shipping charge equals standard_cents (500 cents).
```

- Use `values` to reuse text within one file. The checker expands
  `{{request}}` once in `promise`, `given`, `when`, or `then`.
- Use `tags` to require specific kinds of evidence. Separate API and
  checkout tests can supply the two tags for `threshold`.
- Use `specs` to reference rules in other files. Here the tests read the
  rates from `rates.json` in the project root.

```json
{"free_from_cents": 5000, "standard_cents": 500}
```

Use `contracts` to include child contracts. Paths in `contracts` and `specs`
are relative to the YAML file that lists them. Save this child contract as
`contract/pickup.yml`.

```yaml
id: shop/pickup
system: Store pickup
responsibility: Quote the pickup fee in cents.
obligations:
  quote:
    promise: In-store pickup is free for any order subtotal.
    scenarios:
      local:
        given: The order subtotal is 1000 cents.
        when: The shopper selects in-store pickup.
        then: The pickup fee is zero.
```

The child declares its own ID, so its scenario is `shop/pickup#quote/local`.

</details>

<details>
<summary>Report with all four test outcomes</summary>

The API test passes at $50, but no mapped test supplies the `checkout` tag
for that amount. Only the other two scenarios count toward coverage.
Here is `.obligated/report.json` with the test messages shortened.

```json
{
  "version": 1,
  "contract": "shop",
  "verdict": "incomplete",
  "coverage": {"covered": 2, "total": 3},
  "scenarios": {
    "shop#quote/threshold": [
      {"id": "ShippingTest#test_free_at_threshold", "status": "passed", "tags": ["api"]}
    ],
    "shop#quote/below": [
      {"id": "ShippingTest#test_below", "status": "failed", "message": "Expected 500 cents, got 0"},
      {"id": "CheckoutTest#test_below", "status": "skipped", "message": "Checkout unavailable"}
    ],
    "shop/pickup#quote/local": [
      {"id": "PickupTest#test_local", "status": "not_run"}
    ]
  },
  "missing_tags": {"shop#quote/threshold": ["checkout"]},
  "error": "test/pickup_test.rb: Could not load pickup"
}
```

The skipped checkout test and the pickup test that never ran make the run
`incomplete`. The report still shows the failed assertion for the $49.99 order.

</details>

[How Obligated tests itself](contract/README.md)
