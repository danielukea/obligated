---
name: maintain-obligated
description: Use in the Obligated framework repository to review or revise the shipped obligated skill.
---

# Maintain the Obligated skill

Read `package/.agents/skills/obligated/SKILL.md`.
For approved revisions, keep `.agents/skills/obligated/SKILL.md` identical to the shipped copy.
Keep `maintain-obligated` out of project installs and regeneration inputs.
For review requests, leave shipped files unchanged.

## Identify the decision

Compare the agent's observed action with the expected action on the same task.
If evidence is missing, label the diagnosis unverified.

- For an unspecified product outcome, flag the decision for the owner.
- For a violated promise, identify the implementation defect.
- For a passing check that missed a violation, identify the missing observation.
- For a rule every checker must enforce, review `contract/contract.yml`.

Propose a skill edit only if the guidance contributed to a decision that could recur across projects.

## Minimize the edit

Check which instructions apply to the responsible agent.
Prefer deleting, moving, or clarifying an existing instruction before adding another.
Place each instruction in the section for its task.
State the condition before the action.
Give each sentence one action a reviewer can verify.
Keep trial fixtures and tool choices in the evaluation notes.

## Evaluate a revision

Choose a passing case the edit could disrupt.
In fresh contexts, replay the original task and the passing case with each skill version.
Keep all other inputs fixed.
Compare the observed decisions across versions.
Report regressions and skipped checks.
If the edit shows no benefit, recommend keeping the original wording.
