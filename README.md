# homebrew-c64dev

Homebrew tap for c64dev.

## Install

Install the GitHub CLI with `brew install gh`, then sign in with `gh auth login`
using the account that can read both this tap and the private source repository.

```sh
gh auth setup-git
brew tap muhmi/c64dev
brew trust muhmi/c64dev
brew install --cask c64dev
c64dev --version
```

Release assets are downloaded by `gh release download`, using existing `gh` authentication or
`HOMEBREW_GITHUB_API_TOKEN`. Credentials are never stored in the cask. The
environment token takes precedence over the stored `gh` login and must have
access to the private source repository. Apple Silicon macOS is supported.
The cask installs the prebuilt release binary and removes the download
quarantine before its first launch, so it needs no Command Line Tools.
Access to protected folders or optional devices remains subject to macOS consent.

## Updates

The cask binary is a launcher. `c64dev update` fetches the latest release into
`~/.c64tools/bin/` and runs it from then on; a repository's `.c64dev-version`
pin selects its own release. The cask is `auto_updates`, so `brew upgrade`
leaves it alone; `brew upgrade --cask --greedy c64dev` replaces the launcher.

c64tools CI refreshes the cask after it publishes a release. By hand, with
existing GitHub authentication:

```sh
make bump SHA=<c64tools commit sha>
git add Casks/c64dev.rb
git commit -m 'c64dev: update release'
git push
```

`make bump` reads the release tagged `c64dev-<sha>` and requires its macOS
archive with a matching GitHub asset digest. It does not follow GitHub's
designated latest release.

## Uninstall

```sh
brew uninstall --cask c64dev
brew untrust muhmi/c64dev
brew untap muhmi/c64dev
rm -rf ~/.c64tools
```
