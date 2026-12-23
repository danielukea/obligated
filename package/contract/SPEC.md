# Obligated YAML contract format

Draft 2. The [JSON Schema](schema.json) describes one populated document.
This specification also defines how files compose and how tests refer to
promises. The draft number belongs to this document. YAML has no version field.

## A complete example

In `contract/system.yml` the owner can write this contract.

```yaml
id: shop
system: Shop
responsibility: Let a shopper complete an order.
contracts: [pricing/shipping.yml]
obligations:
  checkout:
    promise: Checkout rejects an empty cart.
    scenarios:
      empty-cart:
        given: The cart has no items.
        when: The shopper submits the order.
        then: Checkout returns an empty-cart error.
```

The child file `contract/pricing/shipping.yml` contains another complete contract.

```yaml
id: shop/shipping
system: Shipping
responsibility: Quote the delivery charge.
obligations:
  quote:
    promise: Orders of 5000 cents or more qualify for free shipping.
    scenarios:
      threshold:
        given: An order subtotal of exactly 5000 cents.
        when: The shopper requests a quote.
        then: The shipping charge is zero.
```

The product scenarios are `shop#checkout/empty-cart` and
`shop/shipping#quote/threshold`. A passing checkout test alone leaves the
shipping scenario uncovered.

## File format

Use one UTF-8 YAML document with string keys and unique keys in every mapping.
Use plain text, quoted strings or block strings for prose. Quote values like
`"yes"`, `"true"`, `"2026-01-01"` and `"0"` that parsers may interpret as other
types. Avoid aliases and merge keys. Field names are case-sensitive. Reject
unknown fields, missing required fields and blank text.

| Field | Meaning |
| --- | --- |
| `id` | Stable, project-wide contract identifier. |
| `system` | Human-readable name of the system or part being described. |
| `responsibility` | What this part of the system owes its callers. |
| `values` | Optional mapping of local names to literal strings. |
| `contracts` | Optional list of child file paths. Omission means no children. |
| `obligations` | Mapping of one or more obligation keys to obligations. |

Each obligation requires a `promise` describing observable behavior and a
`scenarios` mapping with at least one entry. Each scenario requires three
nonblank strings. `given` describes the starting conditions, `when` describes
the action, and `then` describes the outcome a test can observe.

### Values, specifications and evidence

A local name in `{{name}}` expands once in `promise`, `given`, `when` or `then`.
Trim spaces inside the braces. Reject unknown names. Names contain no braces
or whitespace. Keep IDs, tags and paths literal. Each file has its own scope.

An obligation may list files in `specs`. Each scenario using a spec names the
rule it checks. Read the current file when testing that rule. Listing a file
adds no scenarios. A scenario may require `tags`, a list of distinct nonblank
strings. Compare tags exactly, including case.

```yaml
id: articles
system: Articles
responsibility: Publish articles in the agreed format.
values:
  draft: A draft with title and byline exists.
obligations:
  publish:
    specs: [../api/article.json]
    promise: A published article matches the response schema.
    scenarios:
      byline:
        tags: [api]
        given: "{{draft}}"
        when: A reader fetches the published article.
        then: The response includes the byline required by the article schema.
```

## Identity

Contract IDs consist of one or more nonempty segments separated by `/`.
Obligation and scenario keys are each a single segment. Segments exclude
whitespace, `#` and `/`. Preserve case and spelling exactly.

- Obligation ID — `<contract-id>#<obligation-key>`
- Scenario ID — `<contract-id>#<obligation-key>/<scenario-key>`

Moving a file or editing prose keeps its IDs stable. Renaming an ID or key
changes the affected test mappings. Child IDs are declared directly and
never inherit a prefix from a parent.

## Loading a project

1. Load `contract/contract.yml` and `contract/system.yml` as independent roots.
   Only the starter `system.yml` may be empty or whitespace-only. In that case
   skip it before parsing. An explicit YAML null or empty mapping is invalid.
   Use the product ID as the report's `contract`, or the enforcement ID when
   the starter is empty. An explicit child reference to the other root is
   allowed and does not count it twice.
2. Check for duplicate keys before converting a document to a mapping. Validate
   every populated file against [schema.json](schema.json) using JSON Schema
   Draft 2020-12. Provide the file and offending field when validation fails.
3. Follow `contracts` recursively. Resolve each path relative to the file that
   declares it, using forward slashes. Targets must exist inside the project's
   `contract/` directory after resolving symlinks. Only reachable files count.
   Resolve `specs` relative to the declaring file too. Specs may live anywhere
   inside the project after resolving symlinks. A missing spec makes the run
   incomplete. Identify the path in the report's `error`.
4. Count a shared file once. Reject cycles and distinct files with the same
   contract ID. Include every reachable scenario in coverage under its full ID.
5. Stop on invalid inputs. A partial set of contracts cannot yield a fulfilled
   verdict. In particular, reject `references`. Projects using that experimental
   spelling should rename it to `contracts` and verify the child IDs in the report.

The schema checks document structure. File resolution, duplicate detection,
test mappings and observed results require separate checks. See the
[enforcement contract](contract.yml) for coverage and reporting behavior.

## Native evidence and reports

Write [report v1](report.schema.json) to `.obligated/report.json`. Use
`version: 1`, the root `contract` ID, `verdict`, `coverage` with integer
`covered` and `total`, and `scenarios` keyed by full ID. Each entry lists
native results with a suite-unique `id`, `status`, any provided `tags` and the
native assertion in `message` on failure. Use an empty array for an unmapped
scenario. Reuse a test ID across scenarios only for the same native result.

Count a mapped scenario once when the union of its evidence tags satisfies
every required tag, regardless of test status. Report any absent tags in
`missing_tags` by scenario ID. Omit that field when none are missing.
Recompute the totals from the original YAML and reported evidence before
accepting the report. Apply the verdict rules in [contract.yml](contract.yml).

Invalidate stale results before checker startup. Check each required suite
for failures even when every mapped test passes. An unmapped failure makes
the run `incomplete`. Identify the suite and test in `error` and exit nonzero.
Keep its failure out of unrelated scenarios.
