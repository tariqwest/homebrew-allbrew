class Browse < Formula
  desc "The SDK to extract data and interact with any site on the web. Get started with Claude Code, Codex, Eve, Mastra, and more."
  homepage "https://github.com/browserbase/stagehand/tree/main/packages/cli\#readme"
  url "https://registry.npmjs.org/browse/-/browse-0.12.0.tgz"
  sha256 "66754d21269a60563f4d769635380f4e06726cc4f8e4041bf960af82071f2a21"
  license "MIT"

  livecheck do
    url "https://registry.npmjs.org/browse/latest"
    regex(/"version"\s*:\s*"v?([^"\\]+)"/i)
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args, "--min-release-age=0"
    bin.install_symlink libexec.glob("bin/*").select { |f| f.file? || f.symlink? }
    return unless OS.mac?

    search_paths = [libexec.to_s].select { |d| File.directory?(d) }
    return if search_paths.empty?

    mach_o = Utils.safe_popen_read(
      "/usr/bin/find", *search_paths, "-type", "f", "-perm", "+111", "-print0"
    ).split("\0").reject(&:empty?).select do |path|
      Utils.safe_popen_read("/usr/bin/file", "-b", path).include?("Mach-O")
    rescue
      false
    end

    mach_o.each do |path|
      system "/usr/bin/xattr", "-cr", path
      system "/usr/bin/codesign", "--force", "--sign", "-", path
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/browse --version")
  end
end
