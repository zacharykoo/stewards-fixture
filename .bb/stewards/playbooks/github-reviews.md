---
name: github-reviews
kind: review
source: github
phases:
  open:  { stage: review }
  draft: {}
terminal: [merged, closed]
may: [comment, review, approve, spawn-worker]
models:
  steward: codex/gpt-6.2-sol/medium
  worker: codex/gpt-6.2-astra/medium
  reviewer: codex/gpt-6.2-astra/medium
requeue-default: 7d
skip-authors: [dependabot, "dependabot[bot]", "renovate[bot]"]
substantial:
  - "a change to the Go example's public behavior"
  - "an owner-reviewed path from .bb/AGENTS.md"
---

Review a requested PR in `zacharykoo/stewards-fixture` using `.bb/AGENTS.md`.

## open

Start a fresh independent worker with the supplied spawn command and ask it to follow the `pr-reviewer` skill. Have it check the diff and the fixture's two existing CI commands, post the signed verdict with the Stewards review marker, and return the PR URL and findings. Treat changes to `README.md` as owner-reviewed and leave the decision to Zach.

## draft

The first README ticket's independent review happens from its local ticket worker. Keep the PR draft and surface its URL and the review outcome to Zach.
