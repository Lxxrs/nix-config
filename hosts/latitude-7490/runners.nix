# A small VM for the Forgejo runner. A runner executes other people's code
# (npm packages, pull requests), so it must not run on the latitude itself.
{
  inputs,
  config,
  pkgs,
  ...
}:
let
  tap = "vm-codeberg"; # the network "cable" between the latitude and the VM
  mac = "02:00:00:00:00:01";
  hostIp = "10.99.0.1"; # the latitude's end
  vmIp = "10.99.0.2"; # the VM's end
in
{
  imports = [ inputs.microvm.nixosModules.host ];

  # The runner's token for Codeberg. The user "microvm" runs the VM.
  sops.secrets."runner/codeberg_token" = {
    owner = "microvm";
    restartUnits = [ "microvm@runner-codeberg.service" ];
  };

  systemd.services = {
    "microvm@runner-codeberg" = {
      # Every start of the VM begins with an empty disk
      serviceConfig.ExecStartPre = "${pkgs.coreutils}/bin/rm -f /var/lib/microvms/runner-codeberg/jobs.img";
      # Also restart the VM when only its memory, CPUs or disk change
      restartTriggers = [ config.microvm.vms.runner-codeberg.config.config.microvm.declaredRunner ];
    };

    # A fresh VM before Renovate starts (Monday, 04:00 UTC): nothing is left of
    # earlier jobs that could read the bot's token. Also updates the job images.
    runner-codeberg-refresh = {
      startAt = "Mon 04:30";
      serviceConfig.Type = "oneshot";
      script = "systemctl try-restart microvm@runner-codeberg.service";
    };
  };

  # The VM: a NixOS of its own, built and restarted together with the latitude
  microvm.vms.runner-codeberg.config =
    { pkgs, ... }:
    {
      system.stateVersion = "26.11";

      microvm = {
        hypervisor = "qemu";
        vcpu = 2;
        mem = 5120; # MiB. Checking all hosts of this repo needs about 3 GB
        interfaces = [
          {
            type = "tap";
            id = tap;
            inherit mac;
          }
        ];
        # Space for container images and jobs
        volumes = [
          {
            image = "jobs.img";
            mountPoint = "/home";
            size = 20480; # MiB
          }
        ];
        # Hands the token to the VM at boot
        credentialFiles.runner-token = config.sops.secrets."runner/codeberg_token".path;
      };

      networking.useNetworkd = true;

      systemd = {

        network.networks."10-uplink" = {
          matchConfig.MACAddress = mac;
          address = [ "${vmIp}/30" ];
          gateway = [ hostIp ];
          dns = [ "9.9.9.9" ]; # Quad9, because the DNS server at home is blocked
        };

        # Nobody logs in here
        services = {
          # Nobody logs in here
          "serial-getty@ttyS0".enable = false;

          # Tests the firewall from inside, at every start of the VM
          network-check = {
            wantedBy = [ "multi-user.target" ];
            wants = [ "network-online.target" ];
            after = [ "network-online.target" ];
            path = [
              pkgs.curl
              pkgs.netcat
            ];
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              # Failed? Try again every minute. The runner keeps waiting until it passes.
              Restart = "on-failure";
              RestartMode = "direct";
              RestartSec = 60;
              StandardOutput = "journal+console";
            };
            script = ''
              failed=0

              if curl --silent --output /dev/null --retry 5 --retry-all-errors https://codeberg.org; then
                echo "OK: the internet is reachable"
              else
                echo "PROBLEM: no internet"
                failed=1
              fi

              must_be_blocked() {
                if nc -z -w 3 "$2" "$3"; then
                  echo "PROBLEM: $1 is reachable"
                  failed=1
                else
                  echo "OK: $1 is blocked"
                fi
              }
              must_be_blocked "SSH on the latitude" ${hostIp} 22
              must_be_blocked "Grafana on the latitude" 192.168.178.7 3000
              must_be_blocked "the FRITZ!Box" 192.168.178.1 80
              must_be_blocked "Home Assistant" 192.168.178.2 8123

              exit $failed
            '';
          };

          # Only starts if the network check has passed
          forgejo-runner-codeberg = {
            environment.DOCKER_HOST = "unix:///run/podman-jobs/podman.sock";
            serviceConfig = {
              SupplementaryGroups = [ "jobs" ];
              StandardOutput = "journal+console"; # shows up in the latitude's journal
            };
            requires = [ "network-check.service" ];
            wants = [ "user@1000.service" ];
            after = [
              "network-check.service"
              "user@1000.service"
            ];
          };
        };

        sockets.podman.enable = false; # no Podman that runs as root

        tmpfiles.rules = [
          "d /home/jobs 0700 jobs jobs"
          "d /home/jobs/tmp 0700 jobs jobs"
          "d /run/podman-jobs 0750 jobs jobs"
        ];

        user.sockets.podman.socketConfig = {
          ListenStream = [
            "" # replaces the default path, which only "jobs" itself could open
            "/run/podman-jobs/podman.sock"
          ];
          SocketMode = "0660";
        };
      };

      # Rootless Podman: containers belong to the user "jobs", who has no rights in the VM
      virtualisation.podman.enable = true;
      # Download images to the disk. The default, /var/tmp, is in memory here.
      virtualisation.containers.containersConf.settings.engine.image_copy_tmp_dir = "/home/jobs/tmp";
      users.groups.jobs = { };
      users.users.jobs = {
        isNormalUser = true;
        uid = 1000;
        group = "jobs";
        linger = true; # start its Podman at boot, without a login
      };

      services.forgejo-runner.instances.codeberg = {
        enable = true;
        runtimes.podman = false; # this would add the runner to the root Podman's group
        settings = {
          runner = {
            labels = [ "forgejo-runner:docker://docker.io/library/node:26" ];
            capacity = 1; # one job at a time
            timeout = "30m";
          };
          cache.enabled = false; # no files passed on from one job to the next
          container = {
            docker_host = "-"; # jobs get no access to Podman
            privileged = false;
            valid_volumes = [ ]; # jobs can't mount folders of the VM
          };
          server.connections.codeberg = {
            url = "https://codeberg.org/";
            uuid = "33cc6faf-7ed5-4077-b489-c5bac7ba15dd";
          };
        };
        secrets.server.connections.codeberg.token_url = "/run/credentials/@system/runner-token";
      };
    };

  # The latitude's end of the cable
  systemd.network = {
    enable = true;
    wait-online.enable = false;
    networks."10-${tap}" = {
      matchConfig.Name = tap;
      address = [ "${hostIp}/30" ];
    };
  };

  networking = {
    # NetworkManager keeps the real network card, but not the cable
    networkmanager.unmanaged = [ "interface-name:${tap}" ];

    # The VM shares the latitude's internet connection ...
    nat = {
      enable = true;
      internalInterfaces = [ tap ];
    };

    # ... but reaches neither the latitude nor any private network.
    nftables = {
      enable = true;
      tables.runner-vms = {
        family = "inet";
        content = ''
          chain to-latitude {
            type filter hook input priority -10; policy accept;
            iifname "${tap}" drop
          }
          chain through-latitude {
            type filter hook forward priority -10; policy accept;
            iifname "${tap}" ip daddr { 10.0.0.0/8, 100.64.0.0/10, 169.254.0.0/16, 172.16.0.0/12, 192.168.0.0/16 } drop
            iifname "${tap}" meta nfproto ipv6 drop
          }
        '';
      };
    };
  };
}
