---
name: implement-steps
description: "Implement a ticket in small steps, stopping for user review after each one."
disable-model-invocation: true
---

Implement the work described by the user in the spec or tickets, one reviewable step at a time.

If the user passes a ticket reference, fetch it from the issue tracker and state its title before starting. If the reference is ambiguous, ask.

## Plan

1. Restate the problem in two or three sentences, without the solution. Ask the user how they would approach it, and wait. If they say to skip this, move on.
2. Propose a plan of small steps. For each step give: what it changes, the main design decision, the test seam, and a rough size. Aim for under 300 changed lines per step, excluding tests. Say where the plan differs from the user's approach and why. Wait for approval.

## Each step

1. Implement this step only. Call the Skill tool with "mattpocock-skills:tdd" where possible, at the seams agreed in the plan.
2. Run typechecking and the relevant test files.
3. Stop and report: the order to read the changed files in, any decisions that weren't in the plan, and anything you're unsure about.
4. Address the user's feedback until they say to continue. They commit each step themselves. Before starting the next step, check that the working tree is clean; if it isn't, ask.

If a step grows well past its estimated size, stop and propose a split. If a step shows the plan is wrong, stop and propose a new plan.

## Finish

Run the full test suite once.

Then call the Skill tool with "mattpocock-skills:code-review". Some work may be uncommitted, so review `git diff --merge-base <base branch>` plus untracked files (`git ls-files --others --exclude-standard`) instead of its default diff. Report the findings and wait for the user to choose which ones to fix.

Do not execute any git commit or stage commands at any point. Wait for manual user review.
