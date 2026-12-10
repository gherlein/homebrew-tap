# Homebrew formula template for botbrig. scripts/release.sh renders 0.5.0 and
# 92dc4ae718d8375db858f78e976f54e099156be18cd37bcc06cc4b4a97d697fe at release time and opens a PR to gherlein/homebrew-tap. Do not fill the
# placeholders by hand — edit this template, then cut a release.
class Botbrig < Formula
  desc "Run a coding agent (Claude Code) in an isolated, config-driven container"
  homepage "https://github.com/gherlein/botbrig"
  url "https://github.com/gherlein/botbrig/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "92dc4ae718d8375db858f78e976f54e099156be18cd37bcc06cc4b4a97d697fe"
  license "MIT"
  head "https://github.com/gherlein/botbrig.git", branch: "main"

  depends_on :linux          # rootless podman + --userns=keep-id; GNU flock/realpath/sha256sum
  depends_on "podman"        # Homebrew manages the container runtime
  depends_on "python@3.13"   # the launcher shells out to python3

  def install
    # The launcher is not self-contained: it sources lib/*.sh and reaches templates/
    # and image/ relative to its own resolved path. Install the whole tree into
    # libexec and symlink the launcher into bin; the launcher's `readlink -f "$0"`
    # resolves the symlink back to libexec, so the siblings are found.
    libexec.install "botbrig", "lib", "templates", "image", "examples", "Makefile"
    bin.install_symlink libexec/"botbrig"
  end

  def caveats
    <<~EOS
      botbrig runs the agent in rootless podman. Verify it works once:
        podman info
      The container image is pulled from ghcr.io on first launch (--pull=missing),
      or ahead of time:
        podman pull ghcr.io/gherlein/botbrig:latest
      Copy a starter config into your project:
        cp #{libexec}/examples/minimal/botbrig-config.json .
    EOS
  end

  test do
    assert_match "Usage: botbrig", shell_output("#{bin}/botbrig --help")
  end
end
