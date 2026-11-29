# Not in homebrew/core yet. To bump: version and sha256 for macos-aarch64 from
# https://releases.herdr.dev/core/latest.json; ../update.sh does it, and the
# weekly update workflow runs that.
class HerdrCore < Formula
  desc "Terminal runtime for coding agents (hc)"
  homepage "https://herdr.dev/"
  url "https://releases.herdr.dev/core/0.1.22/herdr-core-macos-aarch64.tar.gz"
  sha256 "90798daadefa8d126b90ef0bcdbe9c7dda9c6cfbf011a247065ab5da348f350e"
  license "Apache-2.0"

  livecheck do
    url "https://releases.herdr.dev/core/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  depends_on arch: :arm64
  depends_on :macos

  def install
    # macOS kills this ad-hoc signed binary on first run if it stays quarantined.
    system "/usr/bin/xattr", "-c", "herdr-core"
    bin.install "herdr-core"
    bin.install_symlink "herdr-core" => "hc"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hc --version")
  end
end
