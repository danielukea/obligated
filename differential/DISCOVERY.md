# Differential development engine

**Status** — Discovery proposal. No engine has been built. The experiments below use the existing Obligated language.

## Which layer of correctness is this?

**Obligated defines what a caller may rely on. The differential engine investigates what a caller could distinguish between implementations.**

Imagine two caches regenerated from the same contract. Both pass every native check. At the exact instant a key expires, one returns the value and the other reports a miss. A caller can distinguish the caches with a single read. Whether that difference breaks a promise is a separate question.

The engine's responsibility is to make that distinction reproducible. Its most useful output is a small example that lets an owner decide whether the behavior matters.

| Question | Who answers it? | Evidence or decision |
| --- | --- | --- |
| What behavior do we need? | Owner and consumers | Intended use, expectations and exclusions |
| What have we agreed to guarantee? | Owner through the Obligated contract | Promises and scenarios, including any permitted variation |
| What did each implementation demonstrate? | Native enforcement in each project | Mapped checks, observations and [fulfillment reports](../package/contract/contract.yml) |
| Can a caller distinguish these implementations? | Differential engine | A replayable difference, agreement over named cases, or a gap in observation |
| Could one replace the other for this consumer? | Owner and consumer, using the evidence above | A decision about the behaviors the consumer depends on |

These questions can have different answers. A replacement can preserve every promise and still break a consumer that relied on undocumented ordering. The owner might guarantee the order, or the consumer might need to stop depending on it. The engine should preserve the example either way.

## What should this layer define?

Define **the experiment**. A reviewer should be able to tell what was tried, what could be seen and why two observations counted as equal or different.

| Experiment choice | Example | Boundary of responsibility |
| --- | --- | --- |
| Caller and operations | A cache client can put, read and delete keys. | An adapter translates those actions into each implementation's public interface. Missing operations stay visible. |
| Initial state and controls | Start empty with a clock fixed at zero. | Record whether each adapter actually controlled time. An uncontrolled clock makes an exact-boundary comparison inconclusive. |
| Input histories | Write a key, advance time, read it, then read it again. | Generate concrete sequences, including cases beyond the agreed scenarios. Preserve the sequence for replay. |
| Observations | Capture replies, errors, emitted events and state visible on later reads. | Declare what the observer cannot see. Equal replies alone say nothing about unobserved writes. |
| Comparison rules | An opaque receipt can have a different spelling in each implementation. | Preserve which message it identifies, whether it is reused and what happens when it is acknowledged. Keep raw observations. |
| Search limits | Explore two keys and sequences of up to four operations. | Report which cases actually ran, which were skipped and whether the search was exhaustive within those bounds. |

A useful boundary test is **would changing this rule change what an implementation is allowed to do?** If yes, the decision belongs in the product agreement. If it only changes how we look for evidence, it belongs in the experiment.

For example, choosing to try delays of 9, 10 and 11 seconds is an experiment choice. Deciding that a value may be served one second late changes the promise. An engine must not introduce that tolerance to make two runs agree. If the contract is silent, preserve the difference and ask for a decision.

## First experiment — find the expiry boundary

Use the [roadmap's Zig and Rust caches](../examples/README.md). Start with the same contract revision and the same [regeneration inputs](../contract/system.yml) in two clean projects. Generate each application and its native checks independently. Keep the comparison cases out of both generations. Give neither side the other side's behavior as an answer key.

Start with a hand-written driver and two small adapters. Both must support a fresh empty cache, a controlled clock, a write with a lifetime and a read. Use one key and one value. This is enough to test the idea before designing a general input description language.

Suppose the contract says a key “expires after 10 seconds” and both native suites check at 9 and 11 seconds. Run each row from a fresh cache so a read cannot affect the next case. These are **hypothetical observations**.

| Actions from time zero | Zig | Rust | Evidence |
| --- | --- | --- | --- |
| Store A for 10 seconds, advance 9 seconds, read A | Hit | Hit | Agreement before expiry |
| Store A for 10 seconds, advance 10 seconds, read A | Miss | Hit | A caller can distinguish the two |
| Store A for 10 seconds, advance 11 seconds, read A | Miss | Miss | Agreement after expiry |

The middle row is the finding. Keep the exact actions, both replies and the clock readings. Repeat from fresh state. If the difference disappears, keep the original observation and mark replay as intermittent.

Now ask the owner what a caller should receive at the deadline. If the owner chooses a miss, express that decision in the existing promise and add a boundary scenario. Regenerate both sides from the revised agreement. Replay the finding and try another lifetime to catch a fix tied to 10 seconds. Keep the original and revised results separate.

## Keep observation and judgment separate

For each history, record **paired observations** and, independently, **what the contract says about each side**. A single match percentage loses the most useful cases.

| Observation | What we know | Next action |
| --- | --- | --- |
| Both return the same wrong value | Agreement can coexist with a violation of a known promise. | Check both implementations and why the native checks missed it. |
| Only one returns a value forbidden by the contract | An existing promise distinguishes the outcomes. | Replay against that implementation and strengthen the failing check. |
| Different workers win a queue race, each with one valid lease | Both histories may be permitted. | Check lease exclusivity in each history. Preserve the different winners. |
| The expiry boundary differs and the wording is ambiguous | The contract leaves a caller-visible question open. | Ask the owner whether to guarantee one outcome or permit both. |
| The adapter cannot establish the starting state | The observations are not comparable. | Report the missing control and repair the experiment. |

The engine can make a conformance judgment only where an agreed expectation is available and checked. Otherwise leave it unresolved. Neither the first implementation nor a majority vote establishes the intended answer.

## How far can we automate the search?

Keep the earlier ideas about types, operations and comparisons in the experiment for now. Try them in this order.

1. Replay hand-written histories. Verify that each adapter preserves the difference between a missing key, an empty value and an error.
2. Generate variations around a known boundary. For a positive lifetime measured in whole ticks, try one tick before expiry, exactly at expiry and one tick after. Save the generator seed and the resulting actions.
3. Generate histories where later inputs depend on earlier results. In a queue, refer to the receipt from the first delivery. Each adapter supplies its own actual receipt when the generator attempts a late acknowledgement. Replay against a second delivery to check that the old receipt cannot remove it.

This gives us a way to discover which parts of the machinery are reusable. A project can supply the actions and value ranges in ordinary test code. A shared schema remains an open design question.

## What should a run leave behind?

Keep a separate comparison record alongside the two native reports. A new exploratory case may have no matching scenario. It can reveal a gap without changing either project's reported coverage.

- Identify the contract revision, both builds, adapter versions, controls, comparison rules and related obligation or scenario IDs where available.
- Count attempted histories, comparable histories, agreements, differences and inconclusive cases. Record known violations separately for each side, including violations where both sides agreed.
- For each difference, retain the original actions, raw observations, first differing step and a reduced sequence that still reproduces it. Keep setup and dependencies intact when reducing a sequence.
- State the strongest supported conclusion. “Both caches agreed on all 30 tested reads with a controlled clock” leaves eviction, restarts and other lifetimes open.

## How will we know the engine helps Obligated?

Challenge the experiment itself before using it to propose language changes.

1. **Find a known difference.** Seed an inclusive versus exclusive expiry comparison. Confirm that the runner reports the boundary and can replay it from clean state.
2. **Catch a misleading match.** After the deadline rule is agreed, make both caches return the same stale value. The comparison should show agreement while the independent expectation fails on both sides.
3. **Expose a missing observation.** Disable clock control on one side. The runner should report an inconclusive boundary test.
4. **Test the clarification.** Give fresh generations only the revised contract and normal regeneration inputs. Check whether the boundary difference disappears on both the original and unseen cases.

The first milestone is a reproducible finding that changes a decision about the contract, checks, implementation or experiment. A higher agreement rate alone could just mean we stopped observing something important.

## Observation from the first agent trials

The [setup and regeneration trials](../contract/README.md#running-fresh-agent-trials)
exposed a difference in how the checkers themselves interpret contracts.
The repository's Ruby checker follows `contracts`. All three generated
checkers chose `references`. At the time, the shipped enforcement promise
described the behavior of a referenced child without naming the YAML field.

In disposable copies of the Python and Node.js shipping projects, we added a
child with two uncovered scenarios and changed only the parent's field name.

| Parent field | Python | Node.js |
| --- | --- | --- |
| `contracts: [child.yml]` | 8/8, fulfilled | 8/8, fulfilled |
| `references: [child.yml]` | 8/10, unfulfilled | 8/10, unfulfilled |

The two implementations agreed, even when both silently missed the child
written using this repository's convention.

### Follow-up with a shared specification

The [first draft of the YAML specification](../package/contract/SPEC.md)
uses `contracts`. Three fresh agents received the updated package. In
disposable copies we repeated the same experiment with two unmapped child
scenarios. All three runners rejected `references` and identified the file
and field. With `contracts`, both shipping projects reported 12/14 covered
and the empty project reported 10/12. All three correctly withheld fulfillment.
The totals increased because the package now includes four validation scenarios.

## Open questions

- Can a second system, such as the durable queue, reuse the replay and reporting machinery with only new adapters and cases?
- Which caller assumptions deserve explicit guarantees, and which should remain outside the agreement? See [replacement compatibility and contract adequacy](../DISCOVERY.md#q13-what-makes-a-regenerated-implementation-a-compatible-replacement).
- How often do independent generations share the same mistake? What additional evidence would expose it?
- Which decisions repeatedly resist clear expression in ordinary promises and scenarios? Collect examples before considering syntax changes.
