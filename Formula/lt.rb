class Lt < Formula
  desc "Full Ligus client in the terminal (Ligus is short for ligustica)"
  homepage "https://github.com/langstroth-ai/ligus-term"
  version "0.5.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.5.0/lt-aarch64-apple-darwin"
      sha256 "d030f43f00f517e822d143af3612651989fdc035990aed1c6acf6121a14f8da9"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.5.0/lt-x86_64-apple-darwin"
      sha256 "d2cf87dc25318691ad6de2d7dc777654ca587d87e90992298e43e687ded29b24"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.5.0/lt-aarch64-unknown-linux-musl"
      sha256 "8bd5d20a0969dd65f66f60aa1eebe12371ae4e8b90a9e26890f72c9dfd0f0745"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.5.0/lt-x86_64-unknown-linux-musl"
      sha256 "fa0a9b15c5fecc781431a35127b1be28bda744d31daff4f5ca93b2903dc5d6c8"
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
