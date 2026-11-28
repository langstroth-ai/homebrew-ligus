class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.5.0/ligus-aarch64-apple-darwin"
      sha256 "0d3673a2037aadd7da9c53f389ca91a5ff2c0aea665b4af8986169c8bd4c80c0"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.5.0/ligus-x86_64-apple-darwin"
      sha256 "cc845a690c1aaeb3f0c3400d8ac890e958b6295ae0805db8429b0b99b85bd5c6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.5.0/ligus-aarch64-unknown-linux-musl"
      sha256 "952ae2625f6ef5155e54c549a96c2c09000869a6d3737fecdee26cafa4a8fba1"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.5.0/ligus-x86_64-unknown-linux-musl"
      sha256 "b8a0ecf3ad5792bb291d5f7e39c5f0f987761c74cd755bdbdb5f0416601656b9"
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
