# Secrets for this host. secrets.yaml is encrypted for Lars' age key and this
# host's SSH host key (see .sops.yaml in the repo root). sops-nix decrypts it
# into /run/secrets (RAM only) at boot and on every switch.
{ inputs, ... }:
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  sops = {
    defaultSopsFile = ./secrets.yaml;

    # Decrypt from a systemd service instead of an activation script (the NixOS 26.x way).
    useSystemdActivation = true;

    # The host decrypts with /etc/ssh/ssh_host_ed25519_key (the default when
    # openssh is enabled), so no extra key has to be copied to the machine.

    secrets = {
      # Owned by root for now; the monitoring step hands them to the grafana user.
      "grafana/secret_key" = { };
      "grafana/admin_password" = { };
    };
  };
}
