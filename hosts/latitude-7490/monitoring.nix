# Monitoring: Prometheus collects metrics, Grafana shows them.
# Grafana: http://192.168.178.7:3000, user "lars", password in Bitwarden.
# Prometheus and the exporters on this host only listen on localhost.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.services.prometheus) exporters;
  inherit (config.sops) secrets;
  inherit (config.networking) hostName;

  # Other machines with a node exporter on port 9100 (name = address).
  nodeHosts = {
    opnsense = "192.168.1.1"; # os-node_exporter plugin on the LAN interface
  };

  # A scrape target with a readable name instead of ip:port.
  target = name: address: {
    targets = [ address ];
    labels.instance = name;
  };

  # An exporter running on this host.
  local = port: "127.0.0.1:${toString port}";
in
{
  sops.secrets = {
    "grafana/secret_key" = {
      owner = "grafana";
      restartUnits = [ "grafana.service" ];
    };
    "grafana/admin_password" = {
      owner = "grafana";
      restartUnits = [ "grafana.service" ];
    };
    # Password of the "prometheus" user on the FRITZ!Box
    "fritzbox/password" = {
      owner = "fritz-exporter";
      restartUnits = [ "prometheus-fritz-exporter.service" ];
    };
    # Long-lived access token of the "prometheus" user in Home Assistant
    "homeassistant/token" = {
      owner = "prometheus";
    };
  };

  services.prometheus = {
    enable = true;
    listenAddress = "127.0.0.1";
    retentionTime = "90d";
    globalConfig.scrape_interval = "15s";
    # The build can't see /run/secrets (Home Assistant's token), so only check the syntax.
    checkConfig = "syntax-only";

    exporters = {
      # CPU, RAM, disks, network, temperatures, systemd units
      node = {
        enable = true;
        listenAddress = "127.0.0.1";
        enabledCollectors = [ "systemd" ];
      };
      # SSD health (SMART)
      smartctl = {
        enable = true;
        listenAddress = "127.0.0.1";
      };
      # FRITZ!Box: asks its TR-064 interface, logged in as its own user
      fritz = {
        enable = true;
        listenAddress = "127.0.0.1";
        settings.devices = [
          {
            name = "FRITZ!Box 7530 AX";
            hostname = "192.168.178.1";
            username = "prometheus";
            password_file = secrets."fritzbox/password".path;
          }
        ];
      };
      # SNMP: queries network devices (the CRS310) on Prometheus' behalf
      snmp = {
        enable = true;
        listenAddress = "127.0.0.1";
        # The modules that ship with snmp_exporter, including the "public_v2" login.
        configurationPath = pkgs.runCommand "snmp.yml" { } ''
          cp ${pkgs.prometheus-snmp-exporter.src}/snmp.yml $out
        '';
      };
    };

    scrapeConfigs = [
      {
        job_name = "node";
        static_configs = [
          (target hostName (local exporters.node.port))
        ]
        ++ lib.mapAttrsToList (name: address: target name "${address}:9100") nodeHosts;
      }
      {
        job_name = "smartctl";
        static_configs = [ (target hostName (local exporters.smartctl.port)) ];
      }
      {
        job_name = "fritz";
        # Each scrape asks the FRITZ!Box a lot; the exporter's docs use 60s.
        scrape_interval = "60s";
        static_configs = [ (target "fritzbox" (local exporters.fritz.port)) ];
      }
      {
        job_name = "snmp";
        scrape_interval = "30s";
        metrics_path = "/snmp";
        params = {
          module = [
            "system" # uptime
            "if_mib" # traffic, link status and speed per port
            "hrDevice" # CPU load
            "mikrotik" # temperatures, fans
          ];
          auth = [ "public_v2" ];
        };
        static_configs = [ (target "crs310" "192.168.88.1") ];
        # Prometheus asks the local SNMP exporter, which then queries the device.
        relabel_configs = [
          {
            source_labels = [ "__address__" ];
            target_label = "__param_target";
          }
          {
            target_label = "__address__";
            replacement = local exporters.snmp.port;
          }
        ];
      }
      {
        job_name = "homeassistant";
        scrape_interval = "60s";
        # Home Assistant's own Prometheus integration (the prometheus: entry in configuration.yaml)
        metrics_path = "/api/prometheus";
        authorization.credentials_file = secrets."homeassistant/token".path;
        static_configs = [ (target "raspi5" "192.168.178.2:8123") ];
      }
    ];
  };

  services.grafana = {
    enable = true;
    settings = {
      server = {
        http_addr = "0.0.0.0";
        http_port = 3000;
      };
      security = {
        admin_user = "lars";
        # Grafana reads these files at startup, so the values never enter the Nix store.
        admin_password = "$__file{${secrets."grafana/admin_password".path}}";
        secret_key = "$__file{${secrets."grafana/secret_key".path}}";
      };
    };

    provision = {
      enable = true;
      datasources.settings.datasources = [
        {
          name = "Prometheus";
          type = "prometheus";
          uid = "prometheus";
          url = "http://127.0.0.1:${toString config.services.prometheus.port}";
          isDefault = true;
        }
      ];
      # JSON files in ./dashboards. Edit them there: changes made in the UI aren't saved.
      # Node Exporter Full/BSD: github.com/rfmoz/grafana-dashboards (commit 379822b)
      # Fritz!Exporter: github.com/pdreker/fritz_exporter, misc/grafana (v4.0.3)
      # crs310.json, raspi5.json: written for this repo
      dashboards.settings.providers = [
        {
          name = "homelab";
          # Copied on its own, so the system doesn't depend on the rest of the repo.
          options.path = builtins.path {
            path = ./dashboards;
            name = "grafana-dashboards";
          };
        }
      ];
    };
  };

  # Grafana is reachable from the LAN; Prometheus and the exporters stay local.
  networking.firewall.allowedTCPPorts = [ config.services.grafana.settings.server.http_port ];
}
