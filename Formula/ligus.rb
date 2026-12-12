class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.1/ligus-aarch64-apple-darwin"
      sha256 "4e89c21e5dac87549c257cb791bfa2e012ac461b6ed97192e8bfd22459a64c70"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.1/ligus-x86_64-apple-darwin"
      sha256 "d12a59b20976eb6a6e0c9c34abc2f1f5d31e5bb072bce69f1db56fec0eb373f4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.1/ligus-aarch64-unknown-linux-musl"
      sha256 "fdde046b16eb64d61c9478f3b8881c9f7dc30c0c1d8fb97572d8cd7a935d9cbf"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.8.1/ligus-x86_64-unknown-linux-musl"
      sha256 "66bca2c55f2e8691dd5e4e78b2ae7ab75ddffac9529d9bc45ad93c31dbcb1bef"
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
