class Zig < Formula
  desc "Programming language designed for robustness, optimality, and clarity"
  homepage "https://ziglang.org/"
  license "MIT"
  version "0.18.0-dev.2026+93ba569b8"

  # Homebrew deletes .tbd files by default, but zig needs this one to provide
  # libc when cross-compiling to macOS. (bin/lib on macOS, lib on Linux)
  skip_clean "bin/lib/libc/darwin/libSystem.tbd", "lib/libc/darwin/libSystem.tbd"

  on_macos do
    if Hardware::CPU.arm?
      url "https://ziglang.org/builds/zig-aarch64-macos-0.18.0-dev.2026+93ba569b8.tar.xz"
      sha256 "6e9e4bc20ab2680e8d334658aa641eba1498c5185adba846f64c747ca3ac31ca"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
    if Hardware::CPU.intel?
      url "https://ziglang.org/builds/zig-x86_64-macos-0.18.0-dev.2026+93ba569b8.tar.xz"
      sha256 "c1880a6cacf54dbccc67eb91ede192a5edfcbb0ecaa8c3bd856c8e82483b5a53"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
  end


  on_linux do
    if Hardware::CPU.intel? #Linux intel
      url "https://ziglang.org/builds/zig-x86_64-linux-0.18.0-dev.2026+93ba569b8.tar.xz"
      sha256 "261029d23b9fcfa9d8f5f6addac84b3527e76c539f2e5529ad001d42b0f027ab"

      def install
        bin.install "zig"
        lib.install Dir["lib/*"]
      end
    end
    if Hardware::CPU.arm? #Linux arm
      url "https://ziglang.org/builds/zig-aarch64-linux-0.18.0-dev.2026+93ba569b8.tar.xz"
      sha256 "68415489a70718a81cf1830f022ad12ac05403911a28c631be9adfdc04443417"

      def install
        bin.install "zig"
        lib.install Dir["lib/*"]
      end
    end
  end

  test do
    (testpath/"hello.zig").write <<~EOS
      const std = @import("std");
      pub fn main(init: std.process.Init) !void {
          try std.Io.File.stdout().writeStreamingAll(init.io, "Hello, world!");
      }
    EOS
    system "#{bin}/zig", "build-exe", "hello.zig"
    assert_equal "Hello, world!", shell_output("./hello")

    ENV.delete "CPATH"
    (testpath/"hello.c").write <<~EOS
      #include <stdio.h>
      int main() {
        fprintf(stdout, "Hello, world!");
        return 0;
      }
    EOS
    system "#{bin}/zig", "cc", "hello.c", "-o", "hello"
    assert_equal "Hello, world!", shell_output("./hello")

    # Fails if libSystem.tbd was removed from the keg (see skip_clean above)
    system "#{bin}/zig", "cc", "-target", "x86_64-macos", "hello.c", "-o", "hello-macos"
    assert_match "Mach-O", shell_output("file --brief hello-macos")
  end
end