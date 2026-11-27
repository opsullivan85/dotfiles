# Claude Desktop (chat, Code, Cowork). The FHS build gives MCP servers a normal
# /usr and bundles QEMU for Cowork's VM.
{ inputs, pkgs, ... }:

{
  home.packages = [
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-fhs
  ];
}
