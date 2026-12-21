# c64dev for artists

From nothing to a playing project on your Mac. Open the **Terminal** app,
paste each grey box, press Return and wait for it to finish before the next.

You need a Mac with an Apple chip (M1 or newer) on macOS <!-- macos-minimum -->26.5.1<!-- /macos-minimum --> or newer
(Apple menu → About This Mac) and an internet connection. Installing c64dev
needs no GitHub account; opening the project in step 4 needs a GitHub account
that Roope (muhmi on GitHub) has invited to it.

## 1. Install Homebrew

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

It asks for your Mac password (typing shows nothing) and to press Return. It
can take several minutes; if a window offers to install Command Line Tools,
click Install. When it says **Installation successful!**, it lists
**Next steps**: paste the three lines under "add Homebrew to your PATH", then
close Terminal and open it again.

## 2. Install c64dev and the GitHub tool

```sh
brew install --yes gh muhmi/c64dev/c64dev
```

## 3. Sign in to GitHub

```sh
gh auth login --web --git-protocol https
```

Answer **Y** to "Authenticate Git with your GitHub credentials?". It shows a
one-time code; press Return, your browser opens, sign in and type the code.
Terminal then says **Logged in as** your name.

## 4. Get the project and open it

Replace `PROJECT` with the project name Roope sent you.

```sh
gh repo clone muhmi/PROJECT
cd PROJECT && ./c64devw
```

The first time it says `c64dev: fetching pinned …` while it downloads. Then
the c64dev workbench window opens. Click **Preview demo** and wait
while it builds; the C64 monitor then says **Full demo**. Click **Play** to
watch it (the button turns into **Pause**).

Next time: open Terminal, `cd PROJECT && ./c64devw`.

## Updating

```sh
brew upgrade c64dev
cd PROJECT && git pull
```

## If something goes wrong

- **"You are not logged into any GitHub hosts"**: do step 3.
- **"could not read Username for 'https://github.com'"** (from `git pull`):
  run `gh auth setup-git`.
- **"GraphQL: Could not resolve to a Repository with the name 'muhmi/…'"**
  (from `gh repo clone`): your GitHub account has no access to the project
  yet. Ask Roope for
  an invite, accept it from the email, and try again.
- **"The arm64 architecture is required"**: this is an Intel Mac; c64dev
  does not run on it.
- **"does not run on macOS versions older than Tahoe"**, or c64dev fails
  to start on an older Tahoe release: update macOS to <!-- macos-minimum -->26.5.1<!-- /macos-minimum --> or newer
  in System Settings → General → Software Update.
- **"c64dev: download failed"**: the first run of each project needs the
  internet. Connect and run `./c64devw` again.
- **"command not found: brew"**: finish step 1's Next steps, then reopen
  Terminal.
- **Anything else**: send Roope the whole Terminal text, from the command you
  pasted to the end.
