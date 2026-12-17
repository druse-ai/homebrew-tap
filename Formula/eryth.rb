# eryth: Metal inference engine for LLMs on Apple Silicon, from druse.ai (github.com/druse-ai/eryth).
# Builds the engine from source with clang++ (Xcode Command Line Tools) and installs the `eryth` command
# (engine + OpenAI-compatible server) into its own Python virtualenv.
class Eryth < Formula
  desc "Metal inference engine for LLMs on Apple Silicon, from druse.ai"
  homepage "https://github.com/druse-ai/eryth"
  url "https://github.com/druse-ai/eryth/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "0a909d98e34b7d5c749614b9cf9590bf3e98476192483964bbe3c5aaf35a35ae"
  license "MIT"
  head "https://github.com/druse-ai/eryth.git", branch: "main"

  depends_on arch: :arm64
  depends_on macos: :sequoia # Metal 3.2 kernels
  depends_on "python@3.13"

  def install
    system formula_opt_bin("python@3.13")/"python3.13", "-m", "venv", libexec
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
