class Multplx < Formula
  desc "Coordinate coding agents from the native Mac app and terminal workspace"
  homepage "https://github.com/KashyapTan/Multplx"
  url "https://github.com/KashyapTan/Multplx/archive/f913cc82566857a93a05cbb380e1cb9d37a728fa.tar.gz"
  version "207"
  sha256 "76713f33af8bf72b77dcc83d4b397c41581571d06424e2a64b98db3ec8cee9f4"
  license all_of: ["MIT", "OFL-1.1"]

  bottle do
    root_url "https://github.com/KashyapTan/Multplx/releases/download/brew-f913cc82566857a93a05cbb380e1cb9d37a728fa"
    sha256 arm64_tahoe: "b23d70563d8d1181e08dc00801680c709b0332f3a53d1720b35a78d5bdddeb60"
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
