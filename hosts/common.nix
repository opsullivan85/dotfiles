# Settings shared by every NixOS host. Host-specific ones live in hosts/<name>/.
{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./chrome.nix
    ./gpu.nix
    ./printing.nix
  ];

  # nano is on by default and sets EDITOR=nano system-wide; editors come from
  # home-manager (modules/tui/nvim sets EDITOR).
  programs.nano.enable = false;

  # Runs prebuilt generic-Linux binaries (e.g. zig-built test executables
  # from uvx toolchains) that expect /lib64/ld-linux-x86-64.so.2.
  programs.nix-ld.enable = true;

  # Libraries such binaries dlopen at runtime, e.g. miniquad games
  # (libX11 and friends, GL, Wayland).
  programs.nix-ld.libraries = with pkgs; [
    libx11
    libxi
    libxcursor
    libxrandr
    libxkbcommon
    libGL
    wayland
    alsa-lib
  ];

  # Nix-linked binaries (e.g. cargo builds via nixpkgs' clang) use Nix's glibc
  # loader, which ignores nix-ld, so expose the same libraries to them directly.
  # mkForce because SANE (hosts/printing.nix) also sets it, as a string that
  # can't merge; its /etc/sane-libs is re-added here.
  environment.variables.LD_LIBRARY_PATH = lib.mkForce (
    lib.concatStringsSep ":" (
      [ (lib.makeLibraryPath config.programs.nix-ld.libraries) ]
      ++ lib.optional config.hardware.sane.enable "/etc/sane-libs"
    )
  );

  # Every rebuild adds a generation; without this the store only grows.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true; # weekly hardlink dedupe of the store

  nix.settings = {
    warn-dirty = false; # the tree is dirty on every rebuild
    download-buffer-size = 268435456; # 256 MiB, avoids "download buffer is full"
  };
}
