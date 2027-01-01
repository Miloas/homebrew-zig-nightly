class Zig < Formula
  desc "Programming language designed for robustness, optimality, and clarity"
  homepage "https://ziglang.org/"
  license "MIT"
  version "0.18.0-dev.2074+2d4270e79"

  # Homebrew deletes .tbd files by default, but zig needs this one to provide
  # libc when cross-compiling to macOS. (bin/lib on macOS, lib on Linux)
  skip_clean "bin/lib/libc/darwin/libSystem.tbd", "lib/libc/darwin/libSystem.tbd"

  on_macos do
    if Hardware::CPU.arm?
      url "https://ziglang.org/builds/zig-aarch64-macos-0.18.0-dev.2074+2d4270e79.tar.xz"
      sha256 "5a7b7003b9fe818e9db2e8404c4dca3340a054f88da59d725a935ed001e82a8c"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
    if Hardware::CPU.intel?
      url "https://ziglang.org/builds/zig-x86_64-macos-0.18.0-dev.2074+2d4270e79.tar.xz"
      sha256 "ec59274b0775c33d4d7cddbd766adbd16a0643f214181176b93857f82c1e6b6f"

      def install
        bin.install "zig"
        # https://cvo-23052022.fly.dev/unable-to-find-zig-installation-directory-filenotfound/
        bin.install Dir["lib"]
      end
    end
  end


  on_linux do
    if Hardware::CPU.intel? #Linux intel
      url "https://ziglang.org/builds/zig-x86_64-linux-0.18.0-dev.2074+2d4270e79.tar.xz"
      sha256 "04f0ec8ba8bae36550a145a56a09b02aee724dc9abbe9943919df12b819ecb9d"

      def install
        bin.install "zig"
        lib.install Dir["lib/*"]
      end
    end
    if Hardware::CPU.arm? #Linux arm
      url "https://ziglang.org/builds/zig-aarch64-linux-0.18.0-dev.2074+2d4270e79.tar.xz"
      sha256 "46584e12127c786a965470a0cfe9eb0d5ffecb9db3d4bf6008b3ef4478ba2e73"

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