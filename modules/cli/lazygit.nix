{
  programs.lazygit = {
    enable = true;
    settings.git.paging = {
      colorArg = "always";
      pager = "delta --paging=never";
    };
  };
  programs.zsh.shellAliases.lg = "lazygit";
}
