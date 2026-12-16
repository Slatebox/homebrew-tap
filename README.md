# Slatebox Desktop for macOS

Install the [open-source desktop preview](https://slatebox.com/apps/) on an Apple silicon or Intel Mac with [Homebrew](https://brew.sh/).

```sh
brew install slatebox/tap/slatebox
slatebox-desktop
```

If Homebrew asks for trust, review [the formula](Formula/slatebox.rb) and approve just `slatebox/tap/slatebox`.

Choose Slatebox Cloud, enter your own server URL, or use Docker to run Slatebox locally. Installing the app leaves your servers alone. You can drag the running app to your Dock for quick access.

Homebrew verifies the SHA-256 of the [desktop source](https://github.com/Slatebox/slatebox/tree/fceb96dbc/desktop), installs the locked build dependencies and downloads Electron. The app is built and ad-hoc signed on your Mac. This preview has no Apple notarization.

## Update or remove

```sh
brew upgrade slatebox/tap/slatebox
brew uninstall slatebox/tap/slatebox
```

## Windows, Linux and macOS without Homebrew

With Node.js installed, run `npx slatebox install-desktop`. Choose one installation method per Mac to avoid duplicate apps.

[MIT license](LICENSE)
