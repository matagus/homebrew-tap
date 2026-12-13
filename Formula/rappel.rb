class Rappel < Formula
  desc "GTK app to search coding agent sessions and read the model's replies"
  homepage "https://github.com/matagus/rappel"
  url "https://github.com/matagus/rappel/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"
  license "MIT"
  head "https://github.com/matagus/rappel.git", branch: "main"

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "gtk4"
  depends_on "libadwaita"

  def install
    system "cargo", "install", *std_cargo_args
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
  end
end
