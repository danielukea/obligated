---
name: obligated
description: Help a project owner write or review Obligated YAML obligations and testable scenarios.
---

Follow the [project contracts](../../../contract/). Put each promise in the contract that owns the behavior. Keep keys stable when clarifying wording. Moving a scenario changes its full ID, so check its test mappings.

Write one promise in the owner's words. If one outcome can fail while another still works, give each its own obligation. Give each way to keep the same promise its own scenario.

Use `given` for the starting conditions, `when` for the event, and `then` for one observable result. Local and streamed installs can each check the complete set of starter files.

Use scenario `tags` only for evidence the owner requires. A failing test can still cover a scenario. Fulfillment requires full coverage and a complete run where every mapped test passes.

Ask, “What could break while this check still passes?” Choose an observation that would expose that failure. If two outcomes are plausible, ask the owner which one they expect.

## Example from a notes app

**Bad.** A single scenario covers two changes that can fail independently.

```yaml
obligations:
  persist-note-changes:
    promise: The app persists title updates and deletions across sessions.
    scenarios:
      reopen-after-editing:
        given: The note list contains Milk and Bread.
        when: I rename Milk to Oats, delete Bread, and restart the app.
        then: The list shows the updated title Oats and no longer includes Bread.
```

**Good.** Check each change on its own.

```yaml
obligations:
  rename-note:
    promise: A note keeps its new title when I open the app again.
    scenarios:
      reopen-after-rename:
        given: I have a note called Milk.
        when: I rename it to Oats, close the app, and open it again.
        then: The note list shows that note as Oats.

  delete-note:
    promise: A deleted note stays off the list when I open the app again.
    scenarios:
      reopen-after-delete:
        given: I have a note called Bread.
        when: I delete it, close the app, and open it again.
        then: Bread is gone from the note list.
```
