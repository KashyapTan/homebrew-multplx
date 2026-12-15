class Multplx < Formula
  desc "Coordinate coding agents from the native Mac app and terminal workspace"
  homepage "https://github.com/KashyapTan/Multplx"
  url "https://github.com/KashyapTan/Multplx/archive/24793ef382b84761cca6727837fa2a0541ebf6f8.tar.gz"
  version "143"
  sha256 "16feb48fc9393d715ef01d3b63d045ad84344c817b83d528af518a2c1e451e1e"
  license "MIT"

  bottle do
    root_url "https://github.com/KashyapTan/Multplx/releases/download/brew-24793ef382b84761cca6727837fa2a0541ebf6f8"
    sha256 arm64_tahoe: "10dda4f94af8c35c960cae93a0f81b094ae1a47f1d9c919b87c4652815a083b8"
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
    resources = libexec/"Multplx.app/Contents/Resources"
    bin.install_symlink resources/"multplx", resources/"mx"
  end

  def caveats
    <<~EOS
      Run multplx --app to open the Mac app, or multplx for the terminal.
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
