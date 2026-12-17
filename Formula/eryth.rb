# eryth: Metal inference engine for LLMs on Apple Silicon, from smaltine.ai (github.com/smaltine/eryth).
# Builds the engine from source with clang++ (Xcode Command Line Tools) and installs the `eryth` command
# (engine + OpenAI-compatible server) into its own Python virtualenv.
class Eryth < Formula
  desc "Metal inference engine for LLMs on Apple Silicon, from smaltine.ai"
  homepage "https://github.com/smaltine/eryth"
  url "https://github.com/smaltine/eryth/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "5cf6eb06952d8bb5486082262e79a77ee819b6f7f7146fd144aaa80f8157fc22"
  license "MIT"
  head "https://github.com/smaltine/eryth.git", branch: "main"

  depends_on arch: :arm64
  depends_on macos: :sequoia # Metal 3.2 kernels
  depends_on "python@3.13"

  def install
    system Formula["python@3.13"].opt_bin/"python3.13", "-m", "venv", libexec
    # pip builds the wheel (hatch_build.py runs build.sh) and pulls jinja2 and tokenizers wheels from PyPI
    system libexec/"bin/python", "-m", "pip", "install", "--no-cache-dir", "--disable-pip-version-check", buildpath
    bin.install_symlink libexec/"bin/eryth"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/eryth --version")
    assert_match "usage: eryth serve", shell_output("#{bin}/eryth serve 2>&1", 1)
    assert_match "--model", shell_output("#{bin}/eryth server --help")
  end
end
