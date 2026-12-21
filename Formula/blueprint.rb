class Blueprint < Formula
  desc "Agent harness CLI with independently versioned assets"
  homepage "https://github.com/krerapus/agent-harness-blueprint"
  version "1.7.1"
  license "MIT"

  # Artifacts are produced by agent-harness-blueprint GitHub Releases (source of truth).
  # URLs/sha256 are rewritten by scripts/bump-homebrew-formula.sh after each CLI release.
  on_macos do
    on_arm do
      url "https://github.com/krerapus/agent-harness-blueprint/releases/download/v1.7.1/blueprint_1.7.1_darwin_arm64.tar.gz"
      sha256 "8060ee9e84d940f0a7cab09a98dfd7a2207da40c24a8999e6dbc424d15c5ca6d"
    end
    on_intel do
      url "https://github.com/krerapus/agent-harness-blueprint/releases/download/v1.7.1/blueprint_1.7.1_darwin_amd64.tar.gz"
      sha256 "8060ee9e84d940f0a7cab09a98dfd7a2207da40c24a8999e6dbc424d15c5ca6d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/krerapus/agent-harness-blueprint/releases/download/v1.7.1/blueprint_1.7.1_linux_arm64.tar.gz"
      sha256 "8060ee9e84d940f0a7cab09a98dfd7a2207da40c24a8999e6dbc424d15c5ca6d"
    end
    on_intel do
      url "https://github.com/krerapus/agent-harness-blueprint/releases/download/v1.7.1/blueprint_1.7.1_linux_amd64.tar.gz"
      sha256 "8060ee9e84d940f0a7cab09a98dfd7a2207da40c24a8999e6dbc424d15c5ca6d"
    end
  end

  def install
    # Bash CLI resolves ROOT from the script path and sources lib/ + builtin/ as siblings.
    # Install the full release tree under libexec; expose a bin wrapper.
    libexec.install "blueprint"
    libexec.install "VERSION"
    libexec.install "lib"
    libexec.install "builtin"
    libexec.install "LICENSE" if File.exist?("LICENSE")
    libexec.install "README.md" if File.exist?("README.md")
    libexec.install "contributor" if Dir.exist?("contributor")

    chmod 0755, libexec/"blueprint"
    bin.write_exec_script libexec/"blueprint"
  end

  def caveats
    <<~EOS
      Blueprint ships a minimal builtin bootstrap only.
      Install asset packs after first install:

        blueprint assets install core
        blueprint assets list

      Config:  ~/.config/blueprint/
      Cache:   ~/.cache/blueprint/assets/
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/blueprint --version")
    assert_predicate libexec/"lib/blueprint/assets.sh", :exist?
    assert_predicate libexec/"builtin/templates/entrypoints/HARNESS.md", :exist?
    system bin/"blueprint", "assets", "doctor", "--offline"
  end
end
