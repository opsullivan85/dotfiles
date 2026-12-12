{ pkgs, ... }:

{
  # WGSL (WebGPU shading language). nvim doesn't know the extension, so map it
  # here; the server, parser and VS Code extension all key off the "wgsl" filetype.
  imports = [ ../tui/nvim/options.nix ];

  home.packages = [ pkgs.wgsl-analyzer ];

  dev.nvim = {
    lspServers = [ "wgsl_analyzer" ];
    treesitter = [ "wgsl" ];
    luaConfig = [
      ''
        vim.filetype.add({ extension = { wgsl = "wgsl" } })
      ''
    ];
  };

  # No-op on machines without modules/gui/vscode.nix.
  programs.vscode.profiles.default.extensions = [
    pkgs.vscode-extensions.wgsl-analyzer.wgsl-analyzer
  ];
}
