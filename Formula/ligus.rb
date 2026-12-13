class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.2/ligus-aarch64-apple-darwin"
      sha256 "e59f8ad32822177feb9667cacc831e9e5dc7b17b7b73a27496541ff4414bc077"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.2/ligus-x86_64-apple-darwin"
      sha256 "3510238b1ca3137c446009c576c8d94dd9200d4ed2f49808cb9c064bd22c616c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.2/ligus-aarch64-unknown-linux-musl"
      sha256 "59a5f5f29b9372fa1e4e8c7bf9e85e77d43e3273acf643445d5bce8aa3c39259"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.2/ligus-x86_64-unknown-linux-musl"
      sha256 "be5cddab21c89075f2bcaac15cb0ebb41190bd1c8b566424c1624fce4b30604d"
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
