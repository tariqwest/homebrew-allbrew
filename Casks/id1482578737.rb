cask "id1482578737" do
  version "10.1"
  sha256 :no_check

  url "macappstore://apps.apple.com/app/id1482578737?mt=12"
  name "uTime Universal"
  desc "Install from https://apps.apple.com/app/id1482578737?mt=12"
  homepage "http://uappsios.com/utime"

  livecheck do
    url "https://itunes.apple.com/lookup?id=1482578737"
    regex(/"version"\s*:\s*"([^"]+)"/i)
  end

  depends_on formula: "mas"

  installer script: {
    executable: "mas",
    args: ["install", "1482578737"],
  }

  uninstall delete: "/Applications/uTime Universal.app"

  zap trash: [
    "~/Library/Application Support/uTime Universal",
    "~/Library/Caches/maccatalyst.com.uapps.uTime",
    "~/Library/Preferences/maccatalyst.com.uapps.uTime.plist",
    "~/Library/Saved Application State/maccatalyst.com.uapps.uTime.savedState",
  ]
end
