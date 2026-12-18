require "download_strategy"
require "utils/github"

class AxBiPrivateReleaseDownloadStrategy < CurlDownloadStrategy
  def initialize(url, name, version, headers: nil, **options)
    token = GitHub::API.credentials
    if token.to_s.empty?
      raise CurlDownloadStrategyError, "Sign in with gh auth login using an account with access to defai-digital/ax-bi."
    end

    super(url, name, version, headers: Array(headers) + [
      "Accept: application/octet-stream",
      "Authorization: Bearer #{token}",
    ], **options)
  end
end

cask "ax-bi" do
  version "3.1.0"
  sha256 "83e61db46a99c2dad3fe511a17d262848dbb88463d44e840e4fe4851c260525f"

  url "https://api.github.com/repos/defai-digital/ax-bi/releases/assets/888741277",
      using: AxBiPrivateReleaseDownloadStrategy
  name "AX BI"
  desc "Desktop client and local runtime launcher for AX BI"
  homepage "https://github.com/defai-digital/ax-bi"

  livecheck do
    url "https://github.com/defai-digital/ax-bi.git"
    regex(/^ax-bi-desktop-v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on arch: :arm64
  depends_on macos: :monterey
  depends_on formula: "colima"
  depends_on formula: "lima"
  depends_on formula: "docker"
  depends_on formula: "docker-compose"

  container type: :dmg
  app "AX BI.app"

  zap trash: [
    "~/Library/Application Support/com.axbi.desktop",
    "~/Library/Caches/com.axbi.desktop",
    "~/Library/Logs/com.axbi.desktop",
    "~/Library/Preferences/com.axbi.desktop.plist",
    "~/Library/Saved Application State/com.axbi.desktop.savedState",
  ]
end
