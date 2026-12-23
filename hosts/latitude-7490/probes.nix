# Checks from the outside: does it answer, is its certificate still valid, and
# which domains are free or about to expire. Replaces Uptime Kuma.
# The names live in secrets.yaml, so they never appear in this public repo.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.services.prometheus) exporters;
  inherit (config.sops) secrets;

  # Machines without an exporter of their own (name = address). The others are
  # covered by the TargetDown alert.
  pingHosts = {
    dxp2800 = "192.168.178.3";
  };

  # The lists under "probes" in secrets.yaml. Prometheus notices changes by itself.
  lists = [
    "websites"
    "services"
    "domains_owned"
    "domains_wanted"
  ];
  fromList = name: [ { files = [ secrets."probes/${name}.yml".path ]; } ];

  local = port: "127.0.0.1:${toString port}";

  # Prometheus asks the exporter on this host, which then checks the target.
  # "url" turns the name from the list into what the exporter should check.
  via = exporter: url: [
    {
      source_labels = [ "__address__" ];
      target_label = "instance";
    }
    {
      source_labels = [ "__address__" ];
      target_label = "__param_target";
      replacement = url;
    }
    {
      target_label = "__address__";
      replacement = local exporter.port;
    }
  ];

  # Is a domain registered? Asks a public resolver whether it exists in the DNS.
  # That works for every ending; registries answer in too many different ways.
  domainJob = name: {
    job_name = name;
    scrape_interval = "1h";
    metrics_path = "/probe";
    params.module = [ "domain_missing" ];
    file_sd_configs = fromList name;
    relabel_configs = via exporters.blackbox "https://cloudflare-dns.com/dns-query?name=$1&type=NS";
  };
in
{
  sops.secrets = lib.listToAttrs (
    map (name: {
      name = "probes/${name}.yml";
      value = {
        key = "probes/${name}";
        owner = "prometheus";
      };
    }) lists
  );

  services.prometheus = {
    exporters = {
      blackbox = {
        enable = true;
        listenAddress = "127.0.0.1";
        configFile = (pkgs.formats.yaml { }).generate "blackbox.yml" {
          modules = {
            # The page loads. A page that asks for a login (401, 403) is up, too.
            http = {
              prober = "http";
              http.valid_status_codes = [
                200
                401
                403
              ];
            };
            ping = {
              prober = "icmp";
              icmp.preferred_ip_protocol = "ip4";
            };
            # Succeeds if the domain does NOT exist (DNS status 3, "NXDOMAIN").
            domain_missing = {
              prober = "http";
              http = {
                headers.Accept = "application/dns-json";
                fail_if_body_not_matches_regexp = [ ''"Status": ?3\b'' ];
              };
            };
          };
        };
      };
      # Days until a domain expires (.de and .eu don't publish a date)
      domain = {
        enable = true;
        listenAddress = "127.0.0.1";
      };
    };

    scrapeConfigs = [
      {
        job_name = "ping";
        scrape_interval = "60s";
        metrics_path = "/probe";
        params.module = [ "ping" ];
        static_configs = lib.mapAttrsToList (name: address: {
          targets = [ address ];
          labels.name = name;
        }) pingHosts;
        relabel_configs = via exporters.blackbox "$1" ++ [
          {
            source_labels = [ "name" ];
            target_label = "instance";
          }
          {
            regex = "name";
            action = "labeldrop";
          }
        ];
      }
      {
        job_name = "domain_expiry";
        scrape_interval = "1h";
        scrape_timeout = "30s";
        metrics_path = "/probe";
        file_sd_configs = fromList "domains_owned";
        relabel_configs = via exporters.domain "$1";
      }
      (domainJob "domains_owned")
      (domainJob "domains_wanted")
    ]
    ++
      map
        (name: {
          job_name = name;
          scrape_interval = "60s";
          metrics_path = "/probe";
          params.module = [ "http" ];
          file_sd_configs = fromList name;
          relabel_configs = via exporters.blackbox "$1";
        })
        [
          "websites"
          "services"
        ];
  };
}
