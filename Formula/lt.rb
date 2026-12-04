class Lt < Formula
  desc "Full Ligus client in the terminal (Ligus is short for ligustica)"
  homepage "https://github.com/langstroth-ai/ligus-term"
  version "0.7.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.7.0/lt-aarch64-apple-darwin"
      sha256 "6667b7cfd7dd2f51130b595b4f69296af92a00142d1b7b2b1c96e30e9e8ca020"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.7.0/lt-x86_64-apple-darwin"
      sha256 "30dbab7f90bba434c8066f8c44e3e02b566f5787f7dc513b1a7c810a1d3bef81"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.7.0/lt-aarch64-unknown-linux-musl"
      sha256 "ed8bd384bafb7678a46b884e8bc1f4060893e303ab14d930e05918629707ba3e"
    end
    on_intel do
      url "https://github.com/langstroth-ai/ligus-term/releases/download/v0.7.0/lt-x86_64-unknown-linux-musl"
      sha256 "3ef151dce52e067a3874f78a7be9c90b2fa40f634d8800b741d7f07b8e7d868d"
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
