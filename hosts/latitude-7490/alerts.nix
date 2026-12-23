# Alerts: Prometheus evaluates the rules below, Alertmanager sends what fires to
# a Matrix room. healthchecks.io watches from outside in case this host dies.
# The Matrix account, the room and the healthchecks.io ID live in secrets.yaml,
# so they never appear in this public repo.
{ config, ... }:
let
  inherit (config.sops) placeholder secrets;
  alertmanager = "127.0.0.1:${toString config.services.prometheus.alertmanager.port}";
  bridge = "127.0.0.1:${toString config.services.matrix-alertmanager.port}";
  grafana = "http://192.168.178.7:${toString config.services.grafana.settings.server.http_port}";

  # severity: the colour in Matrix. critical = red, warning = orange, none = blue.
  rule = alert: severity: for: expr: description: {
    inherit alert expr for;
    labels = { inherit severity; };
    annotations = { inherit description; };
  };

  rules = [
    # Machines
    (rule "TargetDown" "critical" "5m" "up == 0" "Prometheus can't reach it (job {{ $labels.job }}).")
    (rule "HostDown" "critical" "5m" ''probe_success{job="ping"} == 0'' "It doesn't answer to ping.")
    (rule "DiskAlmostFull" "warning" "15m"
      ''node_filesystem_avail_bytes{fstype!~"tmpfs|ramfs|devtmpfs|devfs|overlay|squashfs|nullfs|fdescfs"} / node_filesystem_size_bytes < 0.15''
      "{{ $labels.mountpoint }} has only {{ $value | humanizePercentage }} left."
    )
    (rule "RaspiDiskAlmostFull" "warning" "15m"
      ''homeassistant_sensor_unit_percent{entity="sensor.system_monitor_disk_usage"} > 85''
      "{{ $value | printf \"%.0f\" }} % used."
    )
    (rule "SmartFailed" "critical" "5m" "smartctl_device_smart_status != 1"
      "{{ $labels.device }} reports that it is failing. Back up and replace it."
    )
    (rule "SsdWornOut" "warning" "1h" "smartctl_device_percentage_used > 80"
      "{{ $labels.device }} has used {{ $value }} % of its rated writes."
    )
    (rule "SystemdUnitFailed" "warning" "5m" ''node_systemd_unit_state{state="failed"} == 1''
      "{{ $labels.name }} failed. Look at it with: journalctl -u {{ $labels.name }} -b"
    )
    (rule "TemperatureHigh" "warning" "10m" "node_hwmon_temp_celsius > 90"
      "{{ $labels.chip }} {{ $labels.sensor }}: {{ $value }} °C."
    )
    (rule "RaspiTemperatureHigh" "warning" "10m"
      ''homeassistant_sensor_temperature_celsius{entity="sensor.system_monitor_processor_temperature"} > 80''
      "CPU: {{ $value }} °C."
    )
    (rule "SwitchTemperatureHigh" "warning" "10m"
      ''mtxrGaugeValue{mtxrGaugeName=~".*temperature.*"} > 70''
      "{{ $labels.mtxrGaugeName }}: {{ $value }} °C."
    )

    # Websites and services (see probes.nix)
    (rule "SiteDown" "critical" "5m" ''probe_success{job=~"websites|services"} == 0''
      "The page doesn't load."
    )
    (rule "CertificateExpiring" "warning" "1h"
      ''probe_ssl_earliest_cert_expiry{job=~"websites|services"} - time() < 10 * 86400''
      "The certificate runs out in {{ $value | humanizeDuration }}. Its renewal seems to be broken."
    )

    # Domains (see probes.nix). They are checked once an hour, so these look at the
    # last result, and wait for the next one before they fire.
    (rule "DomainFree" "none" "90m" ''last_over_time(probe_success{job="domains_wanted"}[3h]) == 1''
      "It's gone from the DNS: free now, or about to be. Check it at your registrar."
    )
    (rule "OwnDomainGone" "critical" "90m"
      ''last_over_time(probe_success{job="domains_owned"}[3h]) == 1''
      "This domain is yours, but it's gone from the DNS. Check it at your registrar now."
    )
    (rule "OwnDomainExpiring" "warning" "1h" "last_over_time(domain_expiry_days[3h]) >= 0 < 30"
      "It expires in {{ $value }} days."
    )
    (rule "DomainCheckBroken" "warning" "3h"
      ''last_over_time(probe_http_status_code{job=~"domains_.*"}[3h]) != 200''
      "The DNS lookup returned status {{ $value }}, so nobody watches this domain right now."
    )

    # Always fires. healthchecks.io raises the alarm when it stops arriving.
    (rule "Watchdog" "none" "0m" "vector(1)" "The alerting works.")
  ];
in
{
  sops = {
    secrets = {
      "matrix/user" = { };
      "matrix/room" = { };
      "matrix/token".restartUnits = [ "matrix-alertmanager.service" ];
      # Any random password: only Alertmanager may talk to the bridge
      "matrix/bridge_secret".restartUnits = [ "matrix-alertmanager.service" ];
      "healthchecks/uuid" = { };
    };

    templates = {
      # Alertmanager fills the $VARIABLES in its config from this file at startup.
      "alertmanager.env" = {
        content = ''
          BRIDGE_SECRET=${placeholder."matrix/bridge_secret"}
          HEALTHCHECKS_UUID=${placeholder."healthchecks/uuid"}
        '';
        restartUnits = [ "alertmanager.service" ];
      };
      "matrix-alertmanager.env" = {
        content = ''
          MATRIX_USER=${placeholder."matrix/user"}
          MATRIX_ROOMS=matrix/${placeholder."matrix/room"}
        '';
        restartUnits = [ "matrix-alertmanager.service" ];
      };
    };
  };

  services = {
    prometheus = {
      rules = [
        (builtins.toJSON {
          groups = [
            {
              name = "homelab";
              inherit rules;
            }
          ];
        })
      ];

      alertmanagers = [ { static_configs = [ { targets = [ alertmanager ]; } ]; } ];

      alertmanager = {
        enable = true;
        listenAddress = "127.0.0.1";
        environmentFile = config.sops.templates."alertmanager.env".path;
        configuration = {
          route = {
            receiver = "matrix";
            # One message per alert. If Matrix is down, each one is retried on its own.
            group_by = [ "..." ];
            group_wait = "10s";
            group_interval = "5m";
            repeat_interval = "12h";
            routes = [
              {
                receiver = "healthchecks";
                matchers = [ ''alertname="Watchdog"'' ];
                group_interval = "1m";
                repeat_interval = "5m";
              }
              {
                receiver = "matrix";
                matchers = [ ''alertname="DomainFree"'' ];
                repeat_interval = "1w";
              }
            ];
          };
          # If the NAS is down, don't also report every service that runs on it.
          inhibit_rules = [
            {
              source_matchers = [ ''alertname="HostDown"'' ];
              target_matchers = [
                ''alertname="SiteDown"''
                ''job="services"''
              ];
            }
          ];
          receivers = [
            {
              name = "matrix";
              webhook_configs = [
                {
                  url = "http://${bridge}/alerts";
                  http_config.basic_auth = {
                    username = "alertmanager";
                    password = "$BRIDGE_SECRET";
                  };
                }
              ];
            }
            {
              name = "healthchecks";
              webhook_configs = [
                {
                  url = "https://hc-ping.com/$HEALTHCHECKS_UUID";
                  send_resolved = false;
                }
              ];
            }
          ];
        };
      };
    };

    # Turns Alertmanager's webhooks into Matrix messages.
    matrix-alertmanager = {
      enable = true;
      port = 3001;
      homeserverUrl = "https://matrix.org";
      tokenFile = secrets."matrix/token".path;
      secretFile = secrets."matrix/bridge_secret".path;
      # The module would publish these two in the repo. The real values come from
      # matrix-alertmanager.env, which wins over the module's settings.
      matrixUser = "@set-in-sops:matrix.org";
      matrixRooms = [
        {
          receivers = [ "matrix" ];
          roomId = "!set-in-sops";
        }
      ];
    };
    # Shows active alerts and lets you silence them under Alerting > Silences.
    grafana.provision.datasources.settings.datasources = [
      {
        name = "Alertmanager";
        type = "alertmanager";
        uid = "alertmanager";
        url = "http://${alertmanager}";
        jsonData = {
          implementation = "prometheus";
          handleGrafanaManagedAlerts = false;
        };
      }
    ];
  };
  systemd.services.matrix-alertmanager = {
    environment.ALERT_LINKS = "Grafana:${grafana}/alerting/groups";
    serviceConfig.EnvironmentFile = config.sops.templates."matrix-alertmanager.env".path;
  };
}
