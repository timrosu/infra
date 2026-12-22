{
  lib,
  den,
  ...
}:
{
  den = {
    aspects.nixos = {
      includes = with den.aspects; [
        base
        (facter ./facter.json)
        openssh
        shell
        vpn
        # Users
        root
      ];

      nixos = {
        boot = {
          initrd.availableKernelModules = [
            "ata_piix"
            "uhci_hcd"
            "virtio_pci"
            "virtio_scsi"
            "sd_mod"
            "sr_mod"
          ];

          kernel = {
            sysctl = {
              "net.ipv4.conf.all.forwarding" = lib.mkForce true;
              "net.ipv6.conf.all.forwarding" = lib.mkForce true;
            };
          };

          loader = {
            systemd-boot.enable = true;
            efi.canTouchEfiVariables = true;
          };
        };

        fileSystems = {
          "/" = {
            device = "/dev/disk/by-uuid/676e3a1d-c06e-4a3e-b064-b3938a510291";
            fsType = "ext4";
          };

          "/boot" = {
            device = "/dev/disk/by-uuid/79D5-8D51";
            fsType = "vfat";
            options = [
              "fmask=0077"
              "dmask=0077"
            ];
          };
        };

        networking = {
          interfaces.eno1.useDHCP = true;
        };

        swapDevices = [ { device = "/dev/disk/by-uuid/87129bb6-05de-4828-8031-2673a2be7ed4"; } ];
      };
    };

    hosts.x86_64-linux.nixos.users.timrosu = { };
  };
}
