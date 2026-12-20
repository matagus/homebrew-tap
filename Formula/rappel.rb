class Rappel < Formula
  desc "GTK app to search coding agent sessions and read the model's replies"
  homepage "https://github.com/matagus/rappel"
  url "https://github.com/matagus/rappel/archive/refs/tags/v0.3.1.tar.gz"
  sha256 "e675ee21d3df2af964b79cbc26780a3a90c243af9ad743917da0042f5746a790"
  license "MIT"
  head "https://github.com/matagus/rappel.git", branch: "main"

  bottle do
    root_url "https://github.com/matagus/rappel/releases/download/v0.3.1"
    sha256 cellar: :any, arm64_sequoia: "77d0ef54d80a7b42ac12e48fd0612550a3bf85b7631b6031561e708233e0c854"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "gtk4"
  depends_on "libadwaita"

  def install
    system "cargo", "install", *std_cargo_args

    # Assemble a minimal macOS .app bundle so the app appears in Dock/Finder
    # with the right name and icon, and sets up the GTK runtime environment.
    app_dir = libexec/"Rappel.app/Contents"
    (app_dir/"MacOS").mkpath
    (app_dir/"Resources").mkpath

    cp "macos/Info.plist", app_dir/"Info.plist"
    cp "assets/Rappel.icns", app_dir/"Resources/Rappel.icns"

    launcher = app_dir/"MacOS/rappel-launcher"
    launcher.write <<~SH
      #!/bin/bash
      set -euo pipefail
      BREW_PREFIX="#{HOMEBREW_PREFIX}"
      export GDK_PIXBUF_MODULE_FILE="${BREW_PREFIX}/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
      export XDG_DATA_DIRS="${BREW_PREFIX}/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
      export GSETTINGS_SCHEMA_DIR="${BREW_PREFIX}/share/glib-2.0/schemas"
      export GTK_PATH="${BREW_PREFIX}/lib/gtk-4.0"
      exec -a Rappel "#{bin}/rappel" "$@"
    SH
    chmod 0755, launcher

    # Symlink the .app into share so Finder/Spotlight can find it,
    # and provide a bin wrapper that launches via the bundle env.
    share.mkpath
    (share/"Rappel.app").make_symlink libexec/"Rappel.app"
  end

  def caveats
    <<~EOS
      Rappel.app is installed at:
        #{libexec}/Rappel.app
      A symlink is available at:
        #{share}/Rappel.app
      You can open it from Finder or with:
        open #{share}/Rappel.app
    EOS
  end

  test do
    # GUI app with no CLI flags: a headless `brew test` cannot open a window,
    # so smoke-test that the binary exists, is executable and links against
    # the GTK4/libadwaita dylibs it needs at runtime.
    assert_path_exists bin/"rappel"
    assert_predicate bin/"rappel", :executable?
    libs = shell_output("otool -L #{bin}/rappel")
    assert_match "libgtk-4", libs
    assert_match "libadwaita-1", libs
    assert_path_exists libexec/"Rappel.app/Contents/Info.plist"
    assert_path_exists libexec/"Rappel.app/Contents/MacOS/rappel-launcher"
  end
end
