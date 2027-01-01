class DiskAnalyzerCli < Formula
  desc "A CLI to analyze disk usage and identify large files and directories."
  homepage "https://github.com/orestesgaolin/dart_utilities"
  url "https://github.com/orestesgaolin/dart_utilities/archive/refs/tags/disk_analyzer_cli-v2.0.0.tar.gz"
  sha256 "3811ca0272fccd8c2c48a40c2ee6b6e409280a264423cf5a5f1ff4a03760f2b8"
  license "MIT"

  def install
    binary_name = if OS.mac?
                    odie "disk_analyzer_cli does not provide an Intel macOS binary" if Hardware::CPU.intel?
                    "disk_analyzer_cli_macos_arm64.zip"
                  elsif OS.linux?
                    odie "disk_analyzer_cli only provides an x86_64 Linux binary" unless Hardware::CPU.intel?
                    "disk_analyzer_cli_linux_x64.zip"
                  else
                    odie "disk_analyzer_cli is not supported on this platform"
                  end

    binary_url = "https://github.com/orestesgaolin/dart_utilities/releases/download/disk_analyzer_cli-v2.0.0/#{binary_name}"
    binary_sha256 = case binary_name
                    when "disk_analyzer_cli_macos_arm64.zip" then "8550c18cec6c118e2969c78b521d1a8fdab030874f98f1c3329896b0bddeab82"
                    when "disk_analyzer_cli_linux_x64.zip" then "4f9a52714b5646fccbce87bed13f500a4b8a4ba3577108c219693f997639a319"
                    end

    system "curl", "-L", binary_url, "-o", "#{buildpath}/disk_analyzer_cli.zip"
    downloaded_sha256 = Utils.safe_popen_read("shasum", "-a", "256", "#{buildpath}/disk_analyzer_cli.zip").split.first
    odie "Downloaded binary checksum mismatch" if downloaded_sha256 != binary_sha256

    system "unzip", "-q", "#{buildpath}/disk_analyzer_cli.zip", "-d", buildpath
    chmod 0555, "#{buildpath}/bin/disk_analyzer_cli"
    bin.install "#{buildpath}/bin/disk_analyzer_cli"
    lib.install Dir["#{buildpath}/lib/*"]
  end

  test do
    system "#{bin}/disk_analyzer_cli", "--version"
  end
end