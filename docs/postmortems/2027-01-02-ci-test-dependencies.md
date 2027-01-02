# CI test dependencies

Running the full `make test` on a hosted macOS runner failed because Homebrew's
portable Ruby could not load `minitest/autorun`. The same command passed locally;
that did not establish the hosted runner's Ruby dependencies.

The docs/bump tests use only Python's standard library. CI runs them through
`make test-bump` on the existing Ubuntu job. The full `make test` also runs the
Homebrew requirement tests locally. Those Ruby tests remain unverified on hosted
macOS runners.
