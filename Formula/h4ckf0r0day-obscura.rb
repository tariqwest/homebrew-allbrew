class H4ckf0r0dayObscura < Formula
  desc "The headless browser for AI agents and web scraping"
  homepage "https://obscura.sh"
  license "Apache-2.0"
  version "0.2.8"

  on_macos do
    on_arm do
      url "https://github.com/h4ckf0r0day/obscura/releases/download/v#{version}/obscura-aarch64-macos.tar.gz"
      sha256 "399c1359e164a15818af3fc7b4d6831b2ad1ee9b43151e60f30881db96b03736"
    end
    on_intel do
      url "https://github.com/h4ckf0r0day/obscura/releases/download/v#{version}/obscura-x86_64-macos.tar.gz"
      sha256 "f17d82c2f1389126e327f9eaf4b7952499fd28cf0e3000814eee025462323dbe"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/h4ckf0r0day/obscura/releases/download/v#{version}/obscura-aarch64-linux.tar.gz"
      sha256 "8992da970524571f6d41973b66f0f868098db78078e9268118e2d903608a905f"
    end
    on_intel do
      url "https://github.com/h4ckf0r0day/obscura/releases/download/v#{version}/obscura-x86_64-linux.tar.gz"
      sha256 "f651a7f478affbc386d2b1a64b8583893b7d81760fb00de7b1ce75a7f8c244ec"
    end
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"obscura" => "h4ckf0r0day-obscura"
    bin.install_symlink libexec/"obscura" => "obscura"
    return unless OS.mac?

    search_paths = [libexec.to_s, bin.to_s].select { |d| File.directory?(d) }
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
    assert_match version.to_s, shell_output("#{bin}/h4ckf0r0day-obscura --version")
  end
end
