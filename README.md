# homebrew-c64dev

Homebrew tap for c64dev.

**Artists:** start with [c64dev for artists](docs/artists.md).

## Install

The tap is private, so git must be able to clone it, for example through the
GitHub CLI signed in with an account that can read this tap:

```sh
gh auth setup-git
brew install muhmi/c64dev/c64dev
c64dev --version
```

The fully qualified name taps `muhmi/c64dev` and trusts the formula; in a
terminal Homebrew first asks `Do you want to proceed with the trust change?
[y/n]`, answered with a single `y`. Homebrew
pours the prebuilt Apple Silicon bottle from the public c64dev release bucket,
so no Command Line Tools, Xcode or GitHub token are needed and the binary
carries no quarantine attribute. Access to protected folders or optional
devices remains subject to macOS consent.

`c64dev update` moves the launcher's `current` release between `brew upgrade`
runs; `brew upgrade c64dev` replaces the launcher itself.

## Release

c64tools CI publishes the release and its bottle, then refreshes the formula.
By hand, with `gh` authentication that can read muhmi/c64tools:

```sh
make bump SHA=<c64tools commit sha>
git add Formula/c64dev.rb
git commit -m 'c64dev: update release'
git push
```

`make bump` takes the version from the commit's UTC committer time, reads that
release's `SHA256SUMS` and bottle from the bucket, and refuses a bottle whose
binary differs from the manifest.

## Uninstall

```sh
brew uninstall c64dev
brew untap muhmi/c64dev
```
