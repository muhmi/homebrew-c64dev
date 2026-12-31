# homebrew-c64dev

Homebrew tap for c64dev, installable without a GitHub account.

**Artists:** start with [c64dev for artists](docs/artists.md).

## Install

The tap is public; no GitHub account or token is needed. Apple Silicon, macOS
<!-- macos-minimum -->26.5.1<!-- /macos-minimum --> or newer:

```sh
brew install --yes muhmi/c64dev/c64dev
c64dev --version
```

The fully qualified name taps `muhmi/c64dev` and trusts the formula. Without
`--yes`, Homebrew first asks `Do you want to proceed with the trust change?
[y/n]` in a terminal. Homebrew
pours the prebuilt Apple Silicon bottle from the public c64dev release bucket,
so no Command Line Tools, Xcode or GitHub token are needed and the binary
carries no quarantine attribute. Access to protected folders or optional
devices remains subject to macOS consent.

`c64dev update` moves the launcher's `current` release between `brew upgrade`
runs; `brew upgrade c64dev` replaces the launcher itself.

## vice-gsync

The vice-gsync emulator has its own public tap,
[muhmi/homebrew-vice-gsync](https://github.com/muhmi/homebrew-vice-gsync):

```sh
brew install muhmi/vice-gsync/vice-gsync
```

## Release

c64tools CI publishes the release and its bottle, then refreshes the formula.
By hand, with `gh` authentication that can read muhmi/c64tools:

```sh
make bump SHA=<c64tools commit sha>
git add Formula/c64dev.rb README.md docs/artists.md
git commit -m 'c64dev: update release'
git push
```

`make bump` takes the version from the commit's UTC committer time, reads that
release's `SHA256SUMS` and bottle from the bucket, and refuses a bottle whose
binary differs from the manifest. It also writes the minimum macOS from that
commit's `.macos-deployment-target` into every `macos-minimum` marker in the
docs.

## Uninstall

```sh
brew uninstall c64dev
brew untap muhmi/c64dev
```
