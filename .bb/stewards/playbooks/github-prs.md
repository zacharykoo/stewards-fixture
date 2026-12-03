---
name: github-prs
kind: pr
source: github
phases:
  draft: { stage: build }
  open:  { stage: review, stuck: 3d }
terminal: [merged, closed]
may: [comment, request-review, merge, spawn-worker]
models:
  steward: codex/gpt-6.2-sol/medium
  worker: codex/gpt-6.2-sol/medium
  reviewer: codex/gpt-6.2-astra/medium
requeue-default: 2d
---

Steward a labelled PR in `zacharykoo/stewards-fixture` using `.bb/AGENTS.md`. Delegate changes and verification to a worker. Send any decision that the guidance leaves open through Stewards.

## draft

Keep the first README ticket's PR open as a draft for Zach and report its URL and review status. For other fixture PRs, use the review and merge rules in `.bb/AGENTS.md`.

## open

Follow the independent review and CI. Surface the PR URL and outstanding decisions to Zach for owner-reviewed changes. Use the Stewards merge gate for other fixture PRs.
