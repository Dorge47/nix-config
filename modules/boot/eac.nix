{ config, lib, pkgs,... }:
{
  chaotic.cachyos-eac.enable = false;
  chaotic.cachyos-eac.service.enable = true; # Fixes for Epic's easyanticheat_eos_setup
  
  # Update EAC boot entry on rebuild
  boot.loader.grub.extraInstallCommands = lib.mkIf (!config.isSpecialisation) ''
    (
      set -euo pipefail
  
      export PATH=${lib.makeBinPath [
        pkgs.coreutils
        pkgs.util-linux
        config.nix.package
      ]}:$PATH
  
      ESP=/boot
      EAC=$(realpath -e "$1/specialisation/eac")
      DIR="$ESP/EFI/cachyos-eac"
      ENTRY="$ESP/loader/entries/nixos-eac.conf"
      PROFILE=/nix/var/nix/profiles/eac-system
  
      echo "Updating CachyOS EAC boot entry..."
  
      # Ensure the EFI partition is mounted.
      if ! mountpoint -q "$ESP"; then
        echo "ERROR: EFI partition is not mounted." >&2
        exit 1
      fi
  
      # Verify that the required boot files exist.
      for file in kernel initrd init kernel-params; do
        test -f "$EAC/$file"
      done
  
      mkdir -p "$DIR"

      install -m 644 \
        ${pkgs.systemd-boot-cachyos-signed}/systemd-bootx64.efi.signed \
        "$DIR/systemd-bootx64.efi.tmp"
      
      mv -f "$DIR/systemd-bootx64.efi.tmp" \
            "$DIR/systemd-bootx64.efi"
  
      # Use generation-specific filenames.
      ID=$(basename "$EAC" | cut -d- -f1)
      KERNEL="auto-vmlinuz-$ID"
      INITRD="auto-initrd-$ID"
  
      mkdir -p "$DIR" "$ESP/loader/entries"
  
      # Copy files without modifying their signatures.
      install -m 644 "$EAC/kernel" "$DIR/$KERNEL.tmp"
      mv -f "$DIR/$KERNEL.tmp" "$DIR/$KERNEL"
  
      install -m 644 "$EAC/initrd" "$DIR/$INITRD.tmp"
      mv -f "$DIR/$INITRD.tmp" "$DIR/$INITRD"
  
      # Keep the EAC system closure rooted against garbage collection.
      nix-env --profile "$PROFILE" --set "$EAC"
  
      # Generate the updated systemd-boot entry.
      printf 'title NixOS (CachyOS EAC)\nlinux /EFI/cachyos-eac/%s\ninitrd /EFI/cachyos-eac/%s\noptions init=%s/init %s\n' \
        "$KERNEL" \
        "$INITRD" \
        "$EAC" \
        "$(cat "$EAC/kernel-params")" \
        > "$ENTRY.tmp"
  
      # Commit the boot entry after the new files are ready.
      sync -f "$ESP"
      mv -f "$ENTRY.tmp" "$ENTRY"
      sync -f "$ESP"
  
      # Remove obsolete automatically managed boot files.
      for file in "$DIR"/auto-vmlinuz-* "$DIR"/auto-initrd-*; do
        if [ "$file" != "$DIR/$KERNEL" ] &&
           [ "$file" != "$DIR/$INITRD" ]; then
          rm -f -- "$file"
        fi
      done
  
      echo "EAC boot entry successfully updated."
      echo "EAC system: $EAC"
    )
  '';
  specialisation.eac.configuration = {
    boot.kernelPackages =
      lib.mkForce pkgs.linuxPackages_cachyos-eac-bin;

    boot.kernelParams = [
      "lockdown=integrity"
      "iommu.passthrough=0"
      "intel_iommu=on"
      "module.sig_enforce=1"
      "sysctl.kernel.kexec_load_disabled=1"
    ];
    
    security.lsm = lib.mkForce [
      "landlock"
      "lockdown"
      "yama"
      "integrity"
      "bpf"
    ];

    programs.nix-ld.enable = true;

    system.nixos.tags = [ "EAC" ];
    
    home-manager.users.chris.programs.fastfetch = {
      enable = true;
    
      settings = {
        logo = lib.mkForce {
          type = "file";
          source = "${./chaotic-nyx-fastfetch.txt}";
    
          color = {
            "1" = "38;2;0;170;0";
            "2" = "38;2;85;255;85";
            "3" = "38;2;0;153;0";
            "4" = "38;2;41;255;41";
          };
    
          padding.right = 3;
        };
    
        modules = lib.mkDefault [
          "title"
          "separator"
          "os"
          "host"
          "kernel"
          "uptime"
          "packages"
          "shell"
          "display"
          "de"
          "wm"
          "wmtheme"
          "theme"
          "icons"
          "font"
          "cursor"
          "terminal"
          "terminalfont"
          "cpu"
          "gpu"
          "memory"
          "swap"
          "disk"
          "localip"
          "battery"
          "poweradapter"
          "locale"
          "break"
          "colors"
        ];
      };
    };
  };
}
