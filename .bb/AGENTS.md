# Stewards fixture

Work only in `zacharykoo/stewards-fixture` and target its `main` branch. This public Go example has one module and no cross-repo dependencies. GitHub Actions runs `go vet ./...` and `go test ./...` in the `ci` workflow. Run both from the fixture root. The Dockerfile is a local build example. A merge into `main` completes shipping.

File work as local `LOCAL` tickets. Cite the local ticket key in its implementation PR body. The fixture's `stewards-fixture-managed` label is for explicit PR adoption.

Zach (`zacharykoo`) reviews the README, workflow and Stewards guidance. Leave the README pilot PR open for him to merge.

The first README ticket is a draft handoff to Zach. The worker opens a draft PR, runs the fixture checks, and starts the independent reviewer with the supplied reviewer spawn command while the PR is draft. The reviewer verifies the diff and the two CI commands, posts the signed owner-reviewed verdict on the draft, and returns the draft URL and findings. The worker returns that URL, check results, and reviewer outcome to the steward. Keep the PR draft and open for Zach to review and merge. This handoff takes precedence over the usual ready and merge steps in the worker skill.
