class Utim < Formula
  desc "UTIM AI CLI – Universal Terminal Intelligence Manager. An agentic AI coding assistant for your terminal."
  homepage "https://utim.dev"
  url "https://registry.npmjs.org/@emend-ai/utim/-/utim-2.6.9.tgz"
  sha256 "dbaf9aa739871ac3e94be37948ac130fbfc32c75f421195bcce6ed094888b1dc"
  license "SEE LICENSE IN LICENSE"

  livecheck do
    url "https://registry.npmjs.org/%40emend-ai%2Futim/latest"
    regex(/"version"\s*:\s*"v?([^"\\]+)"/i)
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args(ignore_scripts: false), "--min-release-age=0"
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
    assert_match version.to_s, shell_output("#{bin}/utim --version")
  end
end
