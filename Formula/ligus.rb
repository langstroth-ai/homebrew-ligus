class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.6.1/ligus-aarch64-apple-darwin"
      sha256 "3ce5f4e7f855e8af9eccae77ba03add88be043ebbc4d6cf17b192f8999ce7dad"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.6.1/ligus-x86_64-apple-darwin"
      sha256 "6556d71dedc6c4732cea0c6f7b03d687febe08f65cf302aee5e7730054accb4a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.6.1/ligus-aarch64-unknown-linux-musl"
      sha256 "6354e451622b8f19b8abe93fb47b5fb7059a68c598c525f0faec027e0fb18afd"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.6.1/ligus-x86_64-unknown-linux-musl"
      sha256 "859c5903f0eb7367f5975f79347066cdd738acf9c9b5e9fb572ec8406e372546"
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
