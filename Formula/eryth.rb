# eryth: Metal inference engine for LLMs on Apple Silicon from druse.ai (github.com/druse-ai/eryth).
# Builds one native binary from source: the engine with clang++ (Xcode Command Line Tools) and the OpenAI-compatible
# server (server-rs) with cargo, linked together by build.sh. No Python.
class Eryth < Formula
  desc "Metal inference engine for LLMs on Apple Silicon from druse.ai"
  homepage "https://github.com/druse-ai/eryth"
  url "https://github.com/druse-ai/eryth/archive/refs/tags/v0.2.2.tar.gz"
  sha256 "0ae1ad0048e8a1855e754fbb2c360d95ddaf71c16edcb107ea372ef472b41dcb"
  license "MIT"
  head "https://github.com/druse-ai/eryth.git", branch: "main"

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on macos: :sequoia # Metal 3.2 kernels

  def install
    system "./build.sh" # cargo build of server-rs (crates from crates.io, Cargo.lock), then clang++
    bin.install "build/eryth"
  end

  def caveats
    <<~EOS
      Second step: build the drafter weights once per model (12-31% faster decoding, identical output):
        eryth drafters --model <snapshot dir>
      They are made on this Mac from the upstream repos (Qwen's MTP head, 1.7 GB of range requests;
      --with-dflash adds the DFlash 2 drafter) and stored in ~/.cache/eryth, where eryth finds them.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/eryth --version")
    assert_match "usage: eryth serve", shell_output("#{bin}/eryth serve 2>&1", 1)
    assert_match "--model", shell_output("#{bin}/eryth server --help")
    assert_match "usage: eryth drafters", shell_output("#{bin}/eryth drafters 2>&1", 1)
  end
end
