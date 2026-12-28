{ inputs, config, pkgs, lib, specialArgs, ... }:
let
  inherit (specialArgs) CLOUDFLARE_API_TOKEN;
in
{
  imports = [
    ./../configuration.nix
    ./hardware-configuration.nix
  ];

  # Bootloader.
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };
  networking = {
    hostName = "server";
    networkmanager.enable = true;
  };
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  time.timeZone = "America/Chicago";
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    curl
    sudo
    immich
    deluged
  ];
  users.users = {
    deluge = {
      extraGroups = [ "deluge" ];
    };
    tiger = {
      isNormalUser = true;
      description = "Justin";
      extraGroups = [ "networkmanager" "wheel" ];
      packages = with pkgs; [ ];
    };
    # configuration.nix also adds justin to jellyfin, which this host does not define.
    justin.extraGroups = lib.mkForce [ "networkmanager" "wheel" "deluge" ];
  };
  services = {
    deluge = {
      enable = true;
      group = "deluge";
      web = {
        enable = true;
        openFirewall = true;
      };
      config = {
        share_ratio_limit = "1.0";
      };
      dataDir = "/media/deluge";
      openFirewall = true;
    };
    /*
    caddy = {
      enable = true;
      package = pkgs.caddy.withPlugins {
        plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
        hash = "sha256-tubXIDCJnO2mvdnPlZclwDhNGaeeYLSt7lnni3+pXDo=";
      };
      virtualHosts = {
        "immich.jusanhomelab.com" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:2283
            tls {
              dns cloudflare ${CLOUDFLARE_API_TOKEN}
              resolvers 1.1.1.1 1.0.0.1
            }
          '';
        };
        "deluge.jusanhomelab.com" = {
          extraConfig = ''
            reverse_proxy 127.0.0.1:8112
            tls {
              dns cloudflare ${CLOUDFLARE_API_TOKEN}
              resolvers 1.1.1.1 1.0.0.1
            }
          '';
        };
      };
    };
    immich = {
      enable = true;
      host = "0.0.0.0";
      openFirewall = true;
      mediaLocation = "/mnt/nas/immich_migrated";
    };
    */
  };
  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  system.stateVersion = "25.11";
}
