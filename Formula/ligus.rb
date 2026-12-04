class Ligus < Formula
  desc "Headless Ligus client + agent daemon"
  homepage "https://github.com/langstroth-ai/ligus"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.7.0/ligus-aarch64-apple-darwin"
      sha256 "90733b9941bc0c4d4c9b9195b80c57b91571be412107c2261d67e6a08ce6702a"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.7.0/ligus-x86_64-apple-darwin"
      sha256 "91f8cd4ae7e3fe3a3d396f187868bede8f8edd89e41409fdf87fc27c1fdab728"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.7.0/ligus-aarch64-unknown-linux-musl"
      sha256 "f1cd593f9afe7d2c7d325669ec15b15906bc82abb6afe07316817e5e3c376d2a"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus/releases/download/v0.7.0/ligus-x86_64-unknown-linux-musl"
      sha256 "03060335f54b763e98036790f16ad0640de5e8bf0e1d6cb410f8d70c931c8323"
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
