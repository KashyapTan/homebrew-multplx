# Multplx for Homebrew

[Multplx](https://github.com/KashyapTan/Multplx) builds the Mac app, `multplx` and `mx` together.
The [main CI workflow](https://github.com/KashyapTan/Multplx/actions/workflows/ci.yml) publishes the formula after checks pass.
Installation becomes available when [the first formula](Formula/multplx.rb) appears here.

On macOS with Swift 6.2 or newer from Xcode or Command Line Tools, run the following once.

```sh
brew tap kashyaptan/multplx
brew trust --formula kashyaptan/multplx/multplx
brew install multplx
```

Open the app with `multplx --app` or run `multplx` for the terminal workspace.
Quit the app and finish active sessions before running `brew update && brew upgrade multplx`.
See [Getting started](https://github.com/KashyapTan/Multplx/blob/main/docs/getting-started.md) for prerequisites, existing installations and workspace setup.
