class Zig < Formula
  desc "Programming language designed for robustness, optimality, and clarity"
  homepage "https://ziglang.org/"
  license "MIT"
  version "0.18.0-dev.2051+779ca78e4"

  # Homebrew deletes .tbd files by default, but zig needs this one to provide
  # libc when cross-compiling to macOS. (bin/lib on macOS, lib on Linux)
  skip_clean "bin/lib/libc/darwin/libSystem.tbd", "lib/libc/darwin/libSystem.tbd"

  on_macos do
    if Hardware::CPU.arm?
      url "https://ziglang.org/builds/zig-aarch64-macos-0.18.0-dev.2051+779ca78e4.tar.xz"
      sha256 "d7ac1cd0459f6ff202d14b13751c82a4f409f801bd2f3f7ae2fc3d97edd54ba7"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
    if Hardware::CPU.intel?
      url "https://ziglang.org/builds/zig-x86_64-macos-0.18.0-dev.2051+779ca78e4.tar.xz"
      sha256 "46ae8e9c6b37bc3623462565bbeaa5b5ae2482abf8eea8cffad14d83d8d79e8d"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
  end


  on_linux do
    if Hardware::CPU.intel? #Linux intel
      url "https://ziglang.org/builds/zig-x86_64-linux-0.18.0-dev.2051+779ca78e4.tar.xz"
      sha256 "39996b8f952e26723a5bf62ef14db95872d0e744122a4a3f82fd2083bb6da320"

      def install
        bin.install "zig"
        lib.install Dir["lib/*"]
      end
    end
    if Hardware::CPU.arm? #Linux arm
      url "https://ziglang.org/builds/zig-aarch64-linux-0.18.0-dev.2051+779ca78e4.tar.xz"
      sha256 "9751f793a73c673fcbce74e958ea2e708b13a0171dec69b5d762fc815c2adc98"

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