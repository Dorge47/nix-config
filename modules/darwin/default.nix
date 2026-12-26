{ pkgs, inputs, lib, ... }:
{
  imports = [
    ./nix.nix
    ./openssh.nix
    ./../../modules/users/chris-darwin.nix
    ./../../modules/services/qwen-darwin.nix
  ];
  environment.systemPackages = with pkgs; [
    ffmpeg
    fish
    git-crypt
    gnupg
    mosquitto
    nodejs
    p7zip
    pinentry_mac
    pnpm
    python313
  ];
  
  environment.shells = [
    pkgs.fish
  ];
  
  programs.fish = {
    enable = true;
#    shellInit = ''
#    fish_add_path --prepend /run/current-system/sw/bin
#    fish_add_path --prepend /nix/var/nix/profiles/default/bin
#    fish_add_path --append /opt/homebrew/bin
#    fish_add_path --append /opt/homebrew/sbin
#    '';
  };
  
  programs.gnupg.agent.enable = true;
  
  nixpkgs = {
    config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
      "open-webui"
    ];
    hostPlatform = "aarch64-darwin";
  };
  
  system.stateVersion = 6;
  
  system.defaults = {
    CustomUserPreferences = {
      "com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
    };
    dock = {
      autohide = true;
      show-recents = false;
    };
    finder = {
      AppleShowAllExtensions = true;
      FXPreferredViewStyle = "Nlsv";
      ShowMountedServersOnDesktop = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      _FXSortFoldersFirst = true;
    };
    NSGlobalDomain.AppleShowAllExtensions = true;
  };
  
  system.primaryUser = "chris";
}
