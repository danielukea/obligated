const { test } = require("node:test");
const assert = require("node:assert/strict");
const { execFileSync } = require("node:child_process");
const { mkdtempSync, rmSync } = require("node:fs");
const { tmpdir } = require("node:os");
const { join } = require("node:path");

// notes#save/confirmed [ui]
test("test_save", (t) => {
  const dir = mkdtempSync(join(tmpdir(), "notes-"));
  t.after(() => rmSync(dir, { recursive: true }));
  const result = execFileSync("./save", [join(dir, "note"), "Milk"]);
  assert.equal(result.toString(), "Milk\n");
});
