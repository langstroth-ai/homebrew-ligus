class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.3/ligus-aarch64-apple-darwin"
      sha256 "40d10b9d7ba1d8c4cbfc64e3046a85534663df452dca307aac2f1411b508b5fe"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.3/ligus-x86_64-apple-darwin"
      sha256 "80ef71f20595e19d6cfad52f20615e52d9cfeadbd6ecff1bac620442ac165323"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.3/ligus-aarch64-unknown-linux-musl"
      sha256 "8bf81aa33ef11ffe9ad42a7d1e7392de4cb08db24375840368ae750cb6bc1967"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.3/ligus-x86_64-unknown-linux-musl"
      sha256 "47253136a39c17ca05345e265d2b060924eb6efc51c2955f750919e82fc30f10"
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
