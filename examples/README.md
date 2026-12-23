# Roadmap for testing Obligated contracts

Each proposed system tests a different question about what an owner can express
in a contract and what a passing report tells them. The stages suggest an order
for experiments. Each system can be tried independently.

## 1. Start with small, observable promises

| System | What it tests in Obligated | First experiment |
| --- | --- | --- |
| Key-value cache in Zig | Time boundaries and memory limits | Fill a fixed memory region, advance a controlled clock to the exact expiry time of one key and insert another. Check which keys survive and whether the cache allocated outside the region. |
| Document sharing app | Permissions and forbidden side effects | Revoke editing rights while an editor has a document open. Check that the next save is denied and both the stored contents and revision history stay unchanged. |
| Incremental build system | Relationships between executions | Change one shared dependency. Compare the output with a clean build and check that unrelated targets were skipped. |

## 2. Test promises across time, concurrency and failure

| System | What it tests in Obligated | First experiment |
| --- | --- | --- |
| Durable queue | Identity and ownership over time | Let worker A's lease expire, redeliver the same message to B, then send A's late acknowledgement. Check that B can still finish the delivery. |
| Event store | Properties over histories | For each position in a short stream, compare full replay with restoring a snapshot at that position and replaying the remaining events. |
| SQL database with atomic transactions | Multiple valid outcomes and crash boundaries | Interrupt a transfer from balances (100, 100) to (50, 150) during commit. Accept either complete pair after recovery. Repeat after a successful commit response and require (50, 150). |
| Distributed lock service | Guarantees that span components | Pause a lock holder, let another acquire the lock and write, then resume the first. Check that the storage service rejects the stale write even if the old holder still believes it owns the lock. |

## 3. Test composition and regeneration

| System | What it tests in Obligated | First experiment |
| --- | --- | --- |
| Transactional message broker | A promise that crosses queue, storage and event contracts | Interrupt a transaction that acknowledges an input, updates a balance and publishes an event. Inspect all three together after recovery and reject any partial outcome. |
| Programming language designed for AI agents to write correct code | Precise semantics, actionable diagnostics and independent implementations | Give an agent a fixed withdrawal specification and a faulty function that mishandles withdrawing the entire balance. Require a reproducible counterexample. After repair, compare two independently generated interpreters on every input in a small declared range. |

## Compare two independent regenerations of each system

For each system, generate two implementations in different languages from the
same contract. Run the same inputs through both, including cases beyond their
native checks. Save the smallest sequence that makes a difference visible to
a caller. Check each result against the agreed promise, even when both match.

The [differential engine discovery](../differential/DISCOVERY.md) develops
this experiment using a Zig cache and a Rust cache that disagree at the
exact instant a key expires. It describes what to compare, what evidence to
keep and when a difference calls for a decision about the contract.
