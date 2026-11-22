{
  programs.fd = {
    enable = true;
    # Include git-ignored files and folders. Applied as a `fd` shell alias.
    extraOptions = [ "--no-ignore" ];
  };
}
