class Multplx < Formula
  desc "Coordinate coding agents from the native Mac app and terminal workspace"
  homepage "https://github.com/KashyapTan/Multplx"
  url "https://github.com/KashyapTan/Multplx/archive/e28fb4bf31639bd4fcd36d369789354d1d0ccb9a.tar.gz"
  version "201"
  sha256 "fbf3ab6a161e6c99872a3455df850270d2668e4d3eca886e5fbf56010f6be956"
  license all_of: ["MIT", "OFL-1.1"]

  bottle do
    root_url "https://github.com/KashyapTan/Multplx/releases/download/brew-e28fb4bf31639bd4fcd36d369789354d1d0ccb9a"
    sha256 arm64_tahoe: "94eb95f2fbc54de5d9b97b28b41fa46001eaacb21efd8e98d4673ddcfaeb9d32"
  end

  depends_on "rust" => :build
  depends_on "gh"
  depends_on "git"
  depends_on "jq"
  depends_on macos: :sonoma
  depends_on "tmux"

  conflicts_with "mx", because: "both install an mx command"

  def fetch
    # The runtime packager only copies tracked paths. Index the verified
    # archive before fetching dependencies or creating compiler output.
    system "git", "init", "--quiet"
    system "git", "add", "--force", "."
    system "cargo", "fetch", "--locked"
    system "swift", "package", "--package-path", "macos", "--force-resolved-versions", "--disable-sandbox", "resolve"
  end

  def install
    ENV["CARGO_NET_OFFLINE"] = "true"
    system "./macos/build.sh", "--homebrew"
    libexec.install "macos/dist/Multplx.app"
    system "swiftc", "-j", "2", "macos/Packaging/Discovery.swift", "-o", libexec/"multplx-register"
    resources = libexec/"Multplx.app/Contents/Resources"
    bin.install_symlink resources/"multplx", resources/"mx"
  end

  def caveats
    <<~EOS
      Open Multplx (Homebrew) in Applications, or use multplx --app.
      If you installed only the formula, add the Applications launcher with:
        brew install --appdir="$HOME/Applications" kashyaptan/multplx/multplx-app
      Run multplx for the terminal.
      Quit Multplx and finish active sessions before brew upgrade multplx.
      The Mac app uses its own workspace in Application Support.
      First CLI use checks the bundled CLI runtime against your user installation.
    EOS
  end

  test do
    assert_match "home=", shell_output("#{bin}/multplx paths")
    system bin/"mx", "spawn", "--help"
    system "codesign", "--verify", "--strict", libexec/"Multplx.app"
  end
end
