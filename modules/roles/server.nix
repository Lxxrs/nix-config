# Machines that run headless and get deployed from the Mac (latitude-7490).
{
  boot = {
    loader.systemd-boot = {
      # No editing the boot command line, otherwise anyone at the keyboard gets root via init=/bin/sh
      editor = false;

      # Keep only the last 10 versions in the boot menu, so /boot doesn't fill up
      configurationLimit = 10;
    };

    # Start every boot with an empty /tmp
    tmp.cleanOnBoot = true;
  };

  # No man pages, docs or "command not found" database: smaller system, faster deploys.
  # Read the docs on the Mac instead.
  documentation = {
    enable = false;
    man.enable = false;
  };
  programs.command-not-found.enable = false;

  # Firewall on (the default, stated on purpose). Open ports per service, not here.
  networking.firewall.enable = true;

  nix = {
    # Delete versions older than 30 days, once a week
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };

    settings = {
      # When less than 512 MiB are free during a build, delete garbage until 3 GiB are free
      min-free = 512 * 1024 * 1024;
      max-free = 3000 * 1024 * 1024;

      # If the binary cache is unreachable, build locally instead of failing
      fallback = true;
    };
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

  systemd = {
    # After a boot error, keep booting instead of waiting for a keyboard, so SSH stays reachable
    enableEmergencyMode = false;

    # Hardware watchdog: if the system hangs for 15 s, it reboots by itself.
    # If a reboot itself hangs for 30 s, it's forced.
    settings.Manager = {
      RuntimeWatchdogSec = "15s";
      RebootWatchdogSec = "30s";
    };

    # Never sleep
    sleep.settings.Sleep = {
      AllowSuspend = false;
      AllowHibernation = false;
      AllowHybridSleep = false;
      AllowSuspendThenHibernate = false;
    };
  };
}
