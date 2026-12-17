# c64dev for artists

From nothing to a playing project on your Mac. Open the **Terminal** app,
paste each grey box, press Return and wait for it to finish before the next.

You need a Mac with an Apple chip (M1 or newer) on macOS Tahoe or newer
(Apple menu → About This Mac), an internet connection, and a GitHub account that Roope
(muhmi on GitHub) has invited to the project.

## 1. Install Homebrew

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

It asks for your Mac password (typing shows nothing) and to press Return. It
can take several minutes; if a window offers to install Command Line Tools,
click Install. When it says **Installation successful!**, it lists
**Next steps**: paste the three lines under "add Homebrew to your PATH", then
close Terminal and open it again.

## 2. Sign in to GitHub

```sh
brew install gh
gh auth login --web --git-protocol https
```

Answer **Y** to "Authenticate Git with your GitHub credentials?". It shows a
one-time code; press Return, your browser opens, sign in and type the code.
Terminal then says **Logged in as** your name. Then:

```sh
gh auth setup-git
```

## 3. Install c64dev

```sh
brew install muhmi/c64dev/c64dev
```

## 4. Get the project and open it

Replace `PROJECT` with the project name Roope sent you.

```sh
gh repo clone muhmi/PROJECT
cd PROJECT && ./c64devw
```

The first time it says `c64dev: fetching pinned …` while it downloads. The
c64dev workbench window then opens with the C64 screen; pick the full demo or
a part to build and play it.

Next time: open Terminal, `cd PROJECT && ./c64devw`.

## Updating

```sh
brew upgrade c64dev
cd PROJECT && git pull
```

## If something goes wrong

- **"You are not logged into any GitHub hosts"** or **"could not read
  Username for 'https://github.com'"**: do step 2.
- **"Repository not found"** or **"Could not resolve to a Repository"**: your
  GitHub account has no access yet. Ask Roope for an invite, accept it from
  the email, and try again.
- **"The arm64 architecture is required"**: this is an Intel Mac; c64dev
  does not run on it.
- **"does not run on macOS versions older than Tahoe"**: update macOS in
  System Settings → General → Software Update.
- **"c64dev: download failed"**: the first run of each project needs the
  internet. Connect and run `./c64devw` again.
- **"command not found: brew"**: finish step 1's Next steps, then reopen
  Terminal.
