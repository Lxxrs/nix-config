# Machines that run headless and get deployed from the Mac (latitude-7490).
{
  boot.loader.systemd-boot = {
    # No editing the boot command line, otherwise anyone at the keyboard gets root via init=/bin/sh
    editor = false;

    # Keep only the last 10 versions in the boot menu, so /boot doesn't fill up
    configurationLimit = 10;
  };

  nix = {
    # Delete versions older than 30 days, once a week
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };

    # Deploys from the Mac: copying the build over needs a trusted user
    settings.trusted-users = [
      "root"
      "@wheel"
    ];
  };

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    # Log in with SSH keys only, never as root
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Never sleep
  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };
}
