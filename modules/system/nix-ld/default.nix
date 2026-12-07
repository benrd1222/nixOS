# nix-ld: lets ordinary Linux binaries run on NixOS.
# also didn't understand what this was
#
# The problem: a program compiled for a normal distro has the path of the
# dynamic loader baked in (/lib64/ld-linux-x86-64.so.2) and expects shared
# libraries in /usr/lib. NixOS has neither, because everything lives under
# /nix/store. Such a binary fails with the confusing error
# "No such file or directory" even though the file is right there. You hit
# this with things downloaded outside Nix: a release tarball from GitHub,
# language servers that Mason or VS Code download, pip wheels with native
# code, proprietary installers, AppImages that were unpacked.
#
# What nix-ld does: it installs a small shim at the standard loader path.
# When a foreign binary starts, the shim hands over to the real glibc loader
# from the Nix store and tells it to search the libraries listed below
# (through the NIX_LD and NIX_LD_LIBRARY_PATH variables it sets).
#
# What it does not do: it has no effect on software installed through Nix,
# which already carries exact store paths for its libraries.
#
# If a foreign binary still fails with "error while loading shared libraries:
# libfoo.so.N", find the package that provides libfoo and add it to
# `libraries`, then rebuild.
#
# This module is opt-in: add `nix-ld` to a host's module list.
{moduleWithSystem, ...}: {
  flake.nixosModules.nix-ld = moduleWithSystem ({pkgs, ...}: {
    programs = {
      nix-ld = {
        enable = true;
        libraries = with pkgs; [
          util-linux # libuuid, libmount, libblkid
          stdenv.cc.cc # libstdc++ and libgcc_s, needed by nearly all C++ programs
          zlib # libz
          libusb1 # libusb-1.0, for tools that talk to USB devices
        ];
      };
    };
  });
}
