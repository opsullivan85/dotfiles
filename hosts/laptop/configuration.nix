{
  config,
  pkgs,
  theme,
  ...
}:

{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  # Read by hosts/gpu.nix to pick GPU tools.
  hardware.facter.reportPath = ./facter.json;

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10; # /boot is only 1 GB
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "laptop";
  networking.networkmanager.enable = true;
  # The firewall blocks unsolicited inbound traffic, which stops LAN games
  # (Minecraft, Steam, custom servers) from reaching this machine. Trusting the
  # Wi-Fi interface lets them through without per-game port rules. Note this
  # applies to every network wlo1 joins, including public Wi-Fi, not only home.
  networking.firewall.trustedInterfaces = [ "wlo1" ];

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Wayland session: niri (scrolling tiling compositor), launched from a
  # TTY-based greeter rather than GDM/GNOME.
  programs.niri.enable = true;

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --cmd niri-session";
        user = "greeter";
      };
    };
  };

  # Lets greetd's PAM stack unlock (and, if missing, create) the login
  # keyring using your login password, instead of leaving gnome-keyring
  # running but locked and prompting separately.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  # Built-in panel brightness: brightnessctl ships udev rules that make the
  # backlight writable by the "video" group (so no sudo needed).
  services.udev.packages = [ pkgs.brightnessctl ];

  # Noctalia (desktop shell on top of niri) wants these for its
  # wifi/bluetooth/power/battery widgets.
  hardware.bluetooth.enable = true;
  services.power-profiles-daemon.enable = true;
  # Thunar: trash, mounting, network shares and thumbnails.
  services.gvfs.enable = true;
  services.tumbler.enable = true;
  services.upower.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # System-level zsh registers it in /etc/shells; home-manager's programs.zsh
  # (modules/terminal/zsh.nix) handles the actual rc content/plugins.
  programs.zsh.enable = true;

  # faster-whisper-dictate: creates /dev/uinput (group uinput) for typing, and
  # the "input" group lets it read keyboards from /dev/input for the hotkey.
  hardware.uinput.enable = true;

  users.users."owen" = {
    isNormalUser = true;
    description = "Owen";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "scanner"
      "lp"
      "docker" # root-equivalent: anyone in it can mount / into a container
      "wireshark" # lets dumpcap capture packets without sudo
      "input" # read keyboards for faster-whisper-dictate's hotkey
      "uinput" # write virtual keystrokes for faster-whisper-dictate
    ];
    shell = pkgs.zsh;
  };

  nixpkgs.config.allowUnfree = true;

  # Lets generic Linux binaries run, e.g. the standalone Pythons uv downloads
  # (see modules/dev/python.nix). Add libraries here if a wheel needs one.
  programs.nix-ld.enable = true;

  # Docker's daemon is system-level, so it can't be a home-manager unit.
  virtualisation.docker.enable = true;

  # Steam needs system-level pieces (32-bit graphics, udev, firewall).
  programs.steam.enable = true;

  # Wireshark installs system-wide and wraps dumpcap with the capabilities it
  # needs, so the GUI runs as you (no sudo, which breaks X auth). Membership in
  # the "wireshark" group (above) is what allows capturing.
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark; # the Qt GUI; the module's default is CLI-only
  };

  # NvChad's docs recommend this specific font (not the "Mono" variant —
  # icons render smaller with that one) for its file/status icons.
  fonts.packages = [ theme.monoFont.package ];

  # Theme itself is defined once in lib/theme.nix (see flake.nix for how it's
  # threaded through). Noctalia's stylix target is disabled in
  # home/os/nixos/noctalia.nix instead — it's a home-manager-scoped target, not a
  # NixOS one, so it has to be set there. There's no stylix target for
  # plain neovim (only "nixvim"/"nvf", for Nix-DSL configs) — irrelevant
  # here since NvChad is themed separately (nvchadTheme in lib/theme.nix).
  stylix.base16Scheme = theme.base16Scheme;
  stylix.polarity = theme.polarity;
  stylix.fonts.monospace = theme.monoFont;
  stylix.cursor = theme.cursor;

  # Prebuilt Noctalia binaries instead of compiling its C++/Qt core locally.
  nix.settings = {
    # So the plain `nix` CLI (nix develop, nix fmt, nix flake check) works;
    # nixos-rebuild enables these for itself, which hid that they were off.
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  # Kept to the minimum you'd want even if home-manager were completely
  # broken. Everything else (btop, claude-code, git, zsh, tmux, nvim deps)
  # lives in home/.
  environment.systemPackages = with pkgs; [
    # niri starts this on demand when on PATH, giving X11 apps (Steam) a DISPLAY.
    xwayland-satellite
    vim
    wget
    brightnessctl
  ];

  system.stateVersion = "26.05";
}
