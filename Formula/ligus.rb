class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.6.0/ligus-aarch64-apple-darwin"
      sha256 "4857665b777f91f96ec3e2a87a6b479706e789d7bdd9d9a8d988069c63bb47a8"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.6.0/ligus-x86_64-apple-darwin"
      sha256 "9e2515757beef2b1d44c55bc780222782c43d7103c96bf643cc9d0cabcee8fd0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.6.0/ligus-aarch64-unknown-linux-musl"
      sha256 "6f963c27a8420bd60d1840c2e5338d6c4658a97c6103016dc8af47250affe6e1"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.6.0/ligus-x86_64-unknown-linux-musl"
      sha256 "604fe5e5199e7d8d0b3880635856c7ae86ae3a97bfb884f917631300e47b7727"
    end
  end

  def install
    bin.install Dir["ligus-*"].first => "ligus"
  end

  # brew services start ligus: ligus serve with the env file
  # deploy/local/ligus-local configure writes (the box's data dir and
  # settings). Without it, it logs why and stops. One data dir is one
  # process: use this or ligus-local start, not both.
  service do
    run ["/bin/sh", "-c", [
      "f=\"${XDG_CONFIG_HOME:-$HOME/.config}/ligus-serve/ligus-serve.env\"",
      "if [ ! -f \"$f\" ]; then echo \"ligus serve: no $f (run deploy/local/ligus-local configure --role serve)\" >&2; exit 0; fi",
      "set -a; . \"$f\"; set +a",
      "if [ -z \"${LIGUS_DATA_DIR:-}\" ]; then echo \"ligus serve: $f sets no LIGUS_DATA_DIR\" >&2; exit 0; fi",
      "PATH=\"$HOME/.local/bin:$PATH\"",
      "cd \"$LIGUS_DATA_DIR\" || exit 1",
      "exec \"#{opt_bin}/ligus\" serve",
    ].join("; ")]
    environment_variables PATH: std_service_path_env
    keep_alive successful_exit: false
    log_path var/"log/ligus-serve.log"
    error_log_path var/"log/ligus-serve.log"
  end

  test do
    assert_path_exists bin/"ligus"
  end
end
