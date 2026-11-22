{
  programs.ripgrep = {
    enable = true;
    # Include git-ignored files and folders. Written to the ripgreprc file.
    arguments = [ "--no-ignore" ];
  };
}
