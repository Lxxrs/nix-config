# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  pkgs,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # BOOT
  boot = {
    # Bootloader.
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot.enable = true;
    };

    # Use latest kernel.
    kernelPackages = pkgs.linuxPackages_latest;
  };

  # CONSOLE
  # Configure console keymap
  console.keyMap = "de-latin1-nodeadkeys";

  # ENVIRONMENT
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    bat
    fastfetch
    fd
    fish
    fzf
    git
    lua
    neovim
    ripgrep
    rpi-imager
    steam
    tealdeer
    tig
    uv
    yt-dlp
  ];

  # i18n
  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # NETWORKING
  networking = {
    # Define your hostname
    hostName = "t480";

    # Enables wireless support via wpa_supplicant
    # wireless.enable = true;

    # Configure network proxy if necessary
    # proxy.default = "http://user:password@proxy:port/";
    # proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enable networking
    networkmanager.enable = true;

    # Open ports in the firewall.
    # firewall = {
    # allowedTCPPorts = [ ... ];
    # allowedUDPPorts = [ ... ];
    # Or disable the firewall altogether.
    # enable = false;
    # };

  };

  # NIX
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # NIXPKGS
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # PROGRAMS
  # Install firefox.
  programs.firefox.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # SECURITY
  security.rtkit.enable = true;

  # SERVICES
  services = {
    # Enable the GNOME Desktop Environment.
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;

    # Enable the OpenSSH daemon.
    # openssh.enable = true;

    # Enable CUPS to print documents.
    printing.enable = true;

    # Enable sound with pipewire.
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    pulseaudio.enable = false;

    xserver = {
      # Enable the X11 windowing system.
      enable = true;

      # Configure keymap in X11
      xkb = {
        layout = "de";
        variant = "nodeadkeys";
      };

      # Enable touchpad support (enabled default in most desktopManager).
      # xserver.libinput.enable = true;
    };
  };

  # TIME
  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # USERS
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users = {
    lars = {
      isNormalUser = true;
      description = "lars";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      packages = with pkgs; [
        # thunderbird
      ];
      shell = pkgs.fish;
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
