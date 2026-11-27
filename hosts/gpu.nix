# GPU introspection tools, picked from the GPUs in the host's nixos-facter
# report (hardware.facter.reportPath, set in hosts/<name>/configuration.nix).
# Generate or refresh a report with:
#   sudo nix run nixpkgs#nixos-facter -- -o hosts/<name>/facter.json
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cards = config.hardware.facter.report.hardware.graphics_card or [ ];
  # PCI vendor IDs.
  has = hex: lib.any (card: (card.vendor.hex or null) == hex) cards;
  intel = has "8086";
  nvidia = has "10de";
in
{
  # Only the report is wanted here. Facter's own auto-configuration (initrd
  # modules, firmware, bluetooth, ...) would overlap hardware-configuration.nix.
  hardware.facter.enable = lib.mkDefault false;

  # The whole suite, plus intel_gpu_top wrapped with cap_perfmon so it runs
  # without sudo (/run/wrappers/bin comes first on PATH).
  hardware.intel-gpu-tools.enable = intel;
  environment.systemPackages = lib.optional intel pkgs.intel-gpu-tools;

  # nvidia-smi comes with the driver. The host still has to set
  # hardware.nvidia.open to suit its card (NixOS asserts it).
  services.xserver.videoDrivers = lib.mkIf nvidia [ "nvidia" ];
}
