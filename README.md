# stewards-fixture

A tiny public Go project used by [bb-plugins](https://github.com/bitcomplete/bb-plugins)
CI to exercise the stewards onboarding path against a real GitHub repository.

It has a README, a CI workflow, a Dockerfile and a couple of labelled issues on
purpose: the stewards survey reads the repository tree, the workflow commands
and the labels. It holds no secrets, is not deployed anywhere, and exists only
as a test fixture.

## Testing

From the repository root, run:

```sh
go vet ./...
go test ./...
```
