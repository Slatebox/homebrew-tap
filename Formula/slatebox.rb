class Slatebox < Formula
  desc "Desktop client for Slatebox Cloud, self-hosted and local workspaces"
  homepage "https://slatebox.com/apps/"
  url "https://slatebox.com/assets/hubs/apps/slatebox-desktop-source-fceb96dbc.zip"
  version "0.1.0"
  sha256 "a7ca3a990eaf730c964c0ba369b8956d8ce233ed7ecf5993c25551db2af16d47"
  license "MIT"
  revision 2

  depends_on "node" => :build
  depends_on :macos

  # npm ci reads the bundled lockfile. Electron Packager fetches the pinned runtime.
  allow_network_access! :build

  def install
    cd "client" do
      system "npm", "ci", "--ignore-scripts", "--include=dev", "--workspaces=false", "--no-audit", "--no-fund"
      system "node", "build.mjs"
    end
    # Keep the signed bundle intact while Homebrew relocates standalone dylibs.
    bundle = Dir["dist/Slatebox-darwin-*/Slatebox.app"].fetch(0)
    prefix.mkpath
    system "/usr/bin/tar", "-cf", prefix/"Slatebox.tar", "-C", File.dirname(bundle), "Slatebox.app"
    (bin/"slatebox-desktop").write <<~SH
      #!/bin/bash
      if [ "$1" = "--version" ]; then
        echo "#{version}"
        exit 0
      fi
      exec /usr/bin/open "#{opt_prefix}/Slatebox.app"
    SH
  end

  if respond_to?(:post_install_steps)
    post_install_steps do
      if_path_exists "Slatebox.tar", base: :prefix do
        run "/usr/bin/tar", args: ["-xf", "Slatebox.tar"], chdir: "{{prefix}}"
        run "/usr/bin/codesign", args: ["--verify", "--deep", "--strict", "Slatebox.app"], chdir: "{{prefix}}"
        remove "Slatebox.tar", base: :prefix
      end
    end
  else
    # Homebrew releases before the declarative post-install API.
    def post_install
      archive = prefix/"Slatebox.tar"
      return unless archive.exist?

      system "/usr/bin/tar", "-xf", archive, "-C", prefix
      system "/usr/bin/codesign", "--verify", "--deep", "--strict", prefix/"Slatebox.app"
      archive.unlink
    end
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
