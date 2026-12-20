{ modulesPath, config, ... }: {
  # NOTE: sshd on this host comes from modulesPath proxmox-lxc.nix
  imports = [ (modulesPath + "/virtualisation/proxmox-lxc.nix") ];

  boot.isContainer = true;

  virtualisation.docker.enable = true;

  # uptime-kuma moved here from the retired CT-Kuma; vaultwarden config moved
  # here from CT-VaultWarden (data restored from migration backup).
  services.dockerStacks = {
    rustdesk.source = ../../containers/rustdesk;
    uptime-kuma.source = ../../containers/uptime-kuma;
    vaultwarden = {
      source = ../../containers/vaultwarden;
      envFile = config.sops.secrets."docker-stack-vaultwarden-env".path;
    };
  };

  systemd.suppressedSystemUnits = [
    "dev-mqueue.mount"
    "sys-kernel-debug.mount"
    "sys-fs-fuse-connections.mount"
  ];

  system.stateVersion = "26.11";
}
