# homebrew-c64dev

Homebrew tap for c64dev.

## Install

Use the GitHub account that can read both this tap and the private source repository:
Install the GitHub CLI and sign in with `gh auth login` before using this tap.

```sh
gh auth setup-git
brew tap muhmi/c64dev
brew trust muhmi/c64dev
brew install c64dev
c64dev --version
```

Release assets are downloaded by `gh release download`, using existing `gh` authentication or
`HOMEBREW_GITHUB_API_TOKEN`. Credentials are never stored in the formula. Apple
Silicon macOS is supported. The formula installs prebuilt release files into
the Cellar; it does not add a quarantine attribute or request privacy access.
Access to protected folders or optional devices remains subject to macOS consent.

Maintainers refresh the formula after publication with existing GitHub authentication:

```sh
make bump
git add Formula/c64dev.rb
git commit -m 'c64dev: update release'
git push
```

```sh
brew uninstall c64dev
brew untrust muhmi/c64dev
brew untap muhmi/c64dev
```
