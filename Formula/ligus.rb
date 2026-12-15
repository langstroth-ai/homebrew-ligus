class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.10.0/ligus-aarch64-apple-darwin"
      sha256 "1bda0f3e00530415ccd7d2d590758065b81ca3639afa6e7c3e54d8c77fd46c0a"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.10.0/ligus-x86_64-apple-darwin"
      sha256 "f5fcfb562eab0bd5cf013d04846ae33c7fd71642261f080e622be6828daacd44"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.10.0/ligus-aarch64-unknown-linux-musl"
      sha256 "d730115c4a017234d5699e7ebc5b3eaab6a25273f85e626a595f9d72ac5113f3"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.10.0/ligus-x86_64-unknown-linux-musl"
      sha256 "97e45d532b80104a4defdd7c6fd526c8fcf075a08924f61cd8f1e27268c42dbd"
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
