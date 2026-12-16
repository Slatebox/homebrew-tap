class Slatebox < Formula
  desc "Desktop client for Slatebox Cloud, self-hosted and local workspaces"
  homepage "https://slatebox.com/apps/"
  url "https://slatebox.com/assets/hubs/apps/slatebox-desktop-source-fceb96dbc.zip"
  version "0.1.0"
  sha256 "a7ca3a990eaf730c964c0ba369b8956d8ce233ed7ecf5993c25551db2af16d47"
  license "MIT"

  depends_on "node" => :build
  depends_on :macos

  # npm ci reads the bundled lockfile. Electron Packager fetches the pinned runtime.
  allow_network_access! :build
  preserve_rpath
  skip_clean "Slatebox.app"

  def install
    cd "client" do
      system "npm", "ci", "--ignore-scripts", "--include=dev", "--workspaces=false", "--no-audit", "--no-fund"
      system "node", "build.mjs"
    end
    prefix.install Dir["dist/Slatebox-darwin-*/Slatebox.app"].fetch(0)
    (bin/"slatebox-desktop").write <<~SH
      #!/bin/bash
      if [ "$1" = "--version" ]; then
        echo "#{version}"
        exit 0
      fi
      exec /usr/bin/open "#{opt_prefix}/Slatebox.app"
    SH
  end

  def caveats
    <<~EOS
      Run slatebox-desktop to open Slatebox. Choose Cloud, your own server,
      or a local workspace with Docker. No server starts during installation.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/slatebox-desktop --version").strip
    assert_predicate prefix/"Slatebox.app/Contents/MacOS/Slatebox", :executable?
    assert_path_exists prefix/"Slatebox.app/Contents/Resources/app.asar"
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", prefix/"Slatebox.app"
  end
end
