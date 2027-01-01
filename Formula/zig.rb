class Zig < Formula
  desc "Programming language designed for robustness, optimality, and clarity"
  homepage "https://ziglang.org/"
  license "MIT"
  version "0.18.0-dev.2087+e861c5192"

  # Homebrew deletes .tbd files by default, but zig needs this one to provide
  # libc when cross-compiling to macOS. (bin/lib on macOS, lib on Linux)
  skip_clean "bin/lib/libc/darwin/libSystem.tbd", "lib/libc/darwin/libSystem.tbd"

  on_macos do
    if Hardware::CPU.arm?
      url "https://ziglang.org/builds/zig-aarch64-macos-0.18.0-dev.2087+e861c5192.tar.xz"
      sha256 "abbf008d7cc523a48c3c3caa74fb7a0610ce58aec57a7ba6a46da7da16eeafb1"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
    if Hardware::CPU.intel?
      url "https://ziglang.org/builds/zig-x86_64-macos-0.18.0-dev.2087+e861c5192.tar.xz"
      sha256 "b5ce79ca217539a0413e2c66697e96d8f8e5089c338f8b82037beba33c77246f"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
  end


  on_linux do
    if Hardware::CPU.intel? #Linux intel
      url "https://ziglang.org/builds/zig-x86_64-linux-0.18.0-dev.2087+e861c5192.tar.xz"
      sha256 "92f7f3937e4b586fc490dd806ae302de2ab3c05955a81b9ffbc3bf275896eef0"

      def install
        bin.install "zig"
        lib.install Dir["lib/*"]
      end
    end
    if Hardware::CPU.arm? #Linux arm
      url "https://ziglang.org/builds/zig-aarch64-linux-0.18.0-dev.2087+e861c5192.tar.xz"
      sha256 "e3fa2c8b5dccd6654c1b228941bfa76c41949f40f020658718d82a961a056577"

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