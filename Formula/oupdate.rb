# To bump this formula after an oUpdate release:
#   1. Set the version in `url` to the new release tag.
#   2. Download that tag's tarball and set `sha256` to its checksum:
#        curl -sSL -o oupdate.tar.gz https://github.com/akasecurity/oupdate/archive/refs/tags/<TAG>.tar.gz
#        shasum -a 256 oupdate.tar.gz
#   3. Run `brew style Formula/oupdate.rb` and
#      `brew audit --strict --online akasecurity/oupdate/oupdate`, then commit.
# The formula pins one tag, so it can trail the newest release until it is bumped.
class Oupdate < Formula
  desc "Reviews package updates before they land and applies Homebrew and npm updates"
  homepage "https://github.com/akasecurity/oupdate"
  url "https://github.com/akasecurity/oupdate/archive/refs/tags/v0.2.38.tar.gz"
  sha256 "e2008167239f9b8bf798b2fdf9eac41f7221835ad3bf4b0e4542c62e8bde093e"
  license "MIT"

  depends_on "bun"
  # `review`, `gate` and `image` read archives with bsdtar:
  # macOS ships it, and on Linux it comes from libarchive.
  uses_from_macos "libarchive"

  def install
    # oUpdate has no runtime dependencies and no build step
    # (`bun install` only fetches its dev tools), so the source tree is the install.
    libexec.install "src", "assets", "sandbox", "package.json", "LICENSE", "README.md"

    # The wrapper uses the stable opt link, never a versioned Cellar path,
    # so it keeps working after an upgrade and `brew cleanup`.
    path_line = OS.linux? ? %Q(export PATH="#{HOMEBREW_PREFIX}/opt/libarchive/bin:$PATH"\n) : ""
    (bin/"oupdate").write <<~EOS
      #!/bin/sh
      #{path_line}exec "#{HOMEBREW_PREFIX}/bin/bun" "#{opt_libexec}/src/cli.ts" "$@"
    EOS
  end

  def caveats
    <<~EOS
      Run `oupdate setup` once to choose a reviewer model and store its key.
      To schedule the nightly job, pass the stable paths to `oupdate host --launchd-plist`:
        --bun #{HOMEBREW_PREFIX}/bin/bun --app #{opt_libexec}
    EOS
  end

  test do
    assert_path_exists libexec/"src/cli.ts"
    # With no arguments oUpdate prints its usage and exits 2.
    assert_match "usage: oupdate review", shell_output("#{bin}/oupdate 2>&1", 2)
  end
end
