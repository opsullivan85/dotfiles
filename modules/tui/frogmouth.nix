{ pkgs, ... }:

{
  # Markdown browser TUI (navigation history, table of contents, local/remote files).
  home.packages = [ pkgs.frogmouth ];
  programs.zsh.shellAliases.mdf = "frogmouth";
}
