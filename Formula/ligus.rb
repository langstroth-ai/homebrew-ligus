class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.0/ligus-aarch64-apple-darwin"
      sha256 "732a70af57d8d65f4c790b795a55cbcbba1f4af2217b4e55fa2b036dfcedaddc"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.0/ligus-x86_64-apple-darwin"
      sha256 "92f8b3d9202a66d7b5f4c3f7583f0d1e095b84b3085140d227b74c5abe9da69e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.0/ligus-aarch64-unknown-linux-musl"
      sha256 "60eef4af032532bbd754aad1aa18e08049f2d8398377d4b66444ead4a6de7133"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.0/ligus-x86_64-unknown-linux-musl"
      sha256 "8856a71e616b6f88e228b217531cbf52d4aab345501529efa7d5e8e7cd68bc35"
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
