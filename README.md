# homebrew-c64dev

Homebrew tap for c64dev.

## Install

Install the GitHub CLI with `brew install gh`, then sign in with `gh auth login`
using the account that can read both this tap and the private source repository.

```sh
gh auth setup-git
brew tap muhmi/c64dev
brew trust muhmi/c64dev
brew install c64dev
c64dev --version
```

Release assets are downloaded by `gh release download`, using existing `gh` authentication or
`HOMEBREW_GITHUB_API_TOKEN`. Credentials are never stored in the formula. The
environment token takes precedence over the stored `gh` login and must have
access to the private source repository. Apple Silicon macOS is supported.
The formula installs prebuilt release files into
the Cellar; it does not add a quarantine attribute or request privacy access.
Access to protected folders or optional devices remains subject to macOS consent.

Maintainers refresh the formula after publication with existing GitHub authentication:

```sh
make bump
git add Formula/c64dev.rb
git commit -m 'c64dev: update release'
git push
```

`make bump` follows GitHub's designated latest release and requires a macOS
archive with a matching GitHub asset digest. It does not choose by upload date.

## Uninstall

```sh
brew uninstall c64dev
brew untrust muhmi/c64dev
brew untap muhmi/c64dev
```
