{ pkgs, theme, ... }:

{
  # Renders markdown in the terminal; with no arguments, browses the markdown
  # files under the current directory.
  home.packages = [ pkgs.glow ];

  # glow's own width is the terminal width capped at 120, which reads as too
  # narrow on wide terminals. Cap at 160 instead. A fixed `width` in glow.yml
  # would overflow narrow terminals, so the cap lives in this wrapper.
  programs.zsh.initContent = ''
    md() { glow -w "$(( COLUMNS < 160 ? COLUMNS : 160 ))" "$@"; }
  '';

  # Other settings worth knowing: pager (always page), showLineNumbers,
  # preserveNewLines, all (show hidden files in the browser). Style is "auto",
  # i.e. dark/light from the terminal; `glow -s <name|json>` overrides it.
  xdg.configFile."glow/glow.yml".text = ''
    mouse: true
  '';

  # Preview markdown through glow in yazi, via piper (runs a command as a
  # previewer). No-op on machines without modules/tui/yazi.nix.
  programs.yazi = {
    plugins.piper = pkgs.yaziPlugins.piper;
    settings.plugin.prepend_previewers = [
      {
        url = "*.md";
        # No TTY here, so glow can't pick dark/light itself.
        run = ''piper -- CLICOLOR_FORCE=1 glow -w=$w -s=${theme.polarity} "$1"'';
      }
    ];
  };
}
