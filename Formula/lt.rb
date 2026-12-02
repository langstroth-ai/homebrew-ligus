class Lt < Formula
  desc "Full Ligus client in the terminal (Ligus is short for ligustica)"
  homepage "https://github.com/langstroth-ai/ligus-term"
  version "0.6.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.6.0/lt-aarch64-apple-darwin"
      sha256 "aeb9e4f82e9605d47f03223fa0ec269f0088038ce0fd143a9d061b6d6192af89"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.6.0/lt-x86_64-apple-darwin"
      sha256 "bf7fad9f98b0e98469540f1a7fc0db1026610263fbe2ff06814e6fc6c522be73"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.6.0/lt-aarch64-unknown-linux-musl"
      sha256 "8dde32df46293dc693e640806f8cd823233af699b8201f2c2abf1ff036695864"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.6.0/lt-x86_64-unknown-linux-musl"
      sha256 "36e367a683ef5fd86aff9fc9b3c87b01359ce59be8037df2257d2775c44180c7"
    end
  end

  conflicts_with "localtunnel", because: "both install an `lt` binary"

  def install
    bin.install Dir["lt-*"].first => "lt"
    # The asset downloads without the execute bit, and Homebrew only
    # fixes modes after install: make lt runnable before calling it.
    chmod 0755, bin/"lt"
    # lt prints its completions and man page without a device.
    generate_completions_from_executable(bin/"lt", "completions", shells: [:bash, :zsh, :fish])
    (man1/"lt.1").write Utils.safe_popen_read(bin/"lt", "man")
  end

  def caveats
    <<~EOS
      lt keeps its data in ~/.ligus-term (or --data-dir / $LT_DATA_DIR).
      Try it without touching any data: lt --demo
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lt --version")
  end
end
