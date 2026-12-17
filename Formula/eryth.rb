# eryth: Metal inference engine for LLMs on Apple Silicon, from druse.ai (github.com/druse-ai/eryth).
# Builds one native binary from source: the engine with clang++ (Xcode Command Line Tools) and the OpenAI-compatible
# server (server-rs) with cargo, linked together by build.sh. No Python.
class Eryth < Formula
  desc "Metal inference engine for LLMs on Apple Silicon, from druse.ai"
  homepage "https://github.com/druse-ai/eryth"
  url "https://github.com/druse-ai/eryth/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "433f1d742ba501cfe7194d5909603559acf69f253e4b56cd38ea7bf3abfe2aab"
  license "MIT"
  head "https://github.com/druse-ai/eryth.git", branch: "main"

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on macos: :sequoia # Metal 3.2 kernels

  def install
    system "./build.sh" # cargo build of server-rs (crates from crates.io, Cargo.lock), then clang++
    bin.install "build/eryth"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/eryth --version")
    assert_match "usage: eryth serve", shell_output("#{bin}/eryth serve 2>&1", 1)
    assert_match "--model", shell_output("#{bin}/eryth server --help")
  end
end
