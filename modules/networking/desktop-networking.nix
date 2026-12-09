{ pkgs, secrets, ... }:
{
  networking.nameservers = [
    secrets.controlDns # Use the DNS server defined in secrets.nix
  ];
  
#  networking.firewall.allowedTCPPorts = [
#    25565 # Minecraft
#  ];
  
  services.gvfs.enable = true; # smb support
  
  services.openssh.ports = [ 2222 ];
  
  programs.wireshark = {
    enable = true;
    dumpcap.enable = true;
    usbmon.enable = true;
    package = pkgs.wireshark;
  };
}
