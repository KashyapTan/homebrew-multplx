class Multplx < Formula
  desc "Coordinate coding agents from the native Mac app and terminal workspace"
  homepage "https://github.com/KashyapTan/Multplx"
  url "https://github.com/KashyapTan/Multplx/archive/8960fb302194f7932661d144a85abc1547167ccc.tar.gz"
  version "187"
  sha256 "bd9e85e4da6b26a05d9373a691ba337f9606fae7ec167cef540b66001b759d63"
  license all_of: ["MIT", "OFL-1.1"]

  bottle do
    root_url "https://github.com/KashyapTan/Multplx/releases/download/brew-8960fb302194f7932661d144a85abc1547167ccc"
    sha256 arm64_tahoe: "7770e05a177a2e34853ea18bc6ddaccd61170d3abc3a99dd7067819846ab86cd"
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
