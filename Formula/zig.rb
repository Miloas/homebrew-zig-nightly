class Zig < Formula
  desc "Programming language designed for robustness, optimality, and clarity"
  homepage "https://ziglang.org/"
  license "MIT"
  version "0.18.0-dev.2093+9608999b2"

  # Homebrew deletes .tbd files by default, but zig needs this one to provide
  # libc when cross-compiling to macOS. (bin/lib on macOS, lib on Linux)
  skip_clean "bin/lib/libc/darwin/libSystem.tbd", "lib/libc/darwin/libSystem.tbd"

  on_macos do
    if Hardware::CPU.arm?
      url "https://ziglang.org/builds/zig-aarch64-macos-0.18.0-dev.2093+9608999b2.tar.xz"
      sha256 "144d77088ac2f7353678fa443dda534a6190516aea5d3248bb8f5c9765b3dfac"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
    if Hardware::CPU.intel?
      url "https://ziglang.org/builds/zig-x86_64-macos-0.18.0-dev.2093+9608999b2.tar.xz"
      sha256 "db4d3af925b9d9f80eab3840e6b7cc22ca7f1de91013c5817b8abd02c83d7da8"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
  end


  on_linux do
    if Hardware::CPU.intel? #Linux intel
      url "https://ziglang.org/builds/zig-x86_64-linux-0.18.0-dev.2093+9608999b2.tar.xz"
      sha256 "62b2d1eb5bde92f18e5712061c5716e323dde1eb595c664d47773742a1886a83"

      def install
        bin.install "zig"
        lib.install Dir["lib/*"]
      end
    end
    if Hardware::CPU.arm? #Linux arm
      url "https://ziglang.org/builds/zig-aarch64-linux-0.18.0-dev.2093+9608999b2.tar.xz"
      sha256 "d054d5e69a99303076eeea1951317b1463c3a4e3bcd20f3c0af0563f6b33293d"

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