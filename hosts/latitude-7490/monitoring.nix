# Monitoring: Prometheus collects metrics, Grafana shows them.
# Grafana: http://192.168.178.7:3000, user "lars", password in Bitwarden.
# Prometheus and the exporters on this host only listen on localhost.
{ config, lib, ... }:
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
  };

  services.prometheus = {
    enable = true;
    listenAddress = "127.0.0.1";
    retentionTime = "90d";
    globalConfig.scrape_interval = "15s";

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
    };

    scrapeConfigs = [
      {
        job_name = "node";
        static_configs = [
          (target hostName "127.0.0.1:${toString exporters.node.port}")
        ]
        ++ lib.mapAttrsToList (name: address: target name "${address}:9100") nodeHosts;
      }
      {
        job_name = "smartctl";
        static_configs = [ (target hostName "127.0.0.1:${toString exporters.smartctl.port}") ];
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
      # Node Exporter Full/BSD come from github.com/rfmoz/grafana-dashboards (commit 379822b).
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
