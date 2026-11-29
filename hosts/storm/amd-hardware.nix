{ pkgs, ... }:
{
  # Ryzen 7 9700X CPU and Radeon RX 7900 XTX GPU.
  boot.initrd.kernelModules = [ "amdgpu" ];

  hardware = {
    cpu.amd.updateMicrocode = true;
    amdgpu.initrd.enable = true;
    graphics.enable32Bit = true; # graphics.enable is set in modules/base/hardware.nix
  };

  environment.systemPackages = with pkgs; [
    amdgpu_top
    nvtopPackages.amd
    radeontop
    liquidctl
    coolercontrol.coolercontrold
  ];

  # liquidctl 1.16.0's ControlHub driver builds the LED channel bitmask as the
  # sequence 2,4,6,8,10 instead of 1 << i, the convention used by the Hue2
  # driver next door and by this same file's _write_fixed_duty. 0x01 is never
  # emitted, so LED channel 1 - the front F360 - is unreachable via every
  # channel name including sync, and stays on the firmware's white. The CLI and
  # coolercontrold's liqctld share this derivation, so one patch fixes both.
  # Remove once https://github.com/liquidctl/liquidctl fixes it upstream; the
  # --replace-fail below turns the build red when that happens.
  nixpkgs.overlays = [
    (_final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_pyfinal: pyprev: {
          liquidctl = pyprev.liquidctl.overrideAttrs (old: {
            postPatch = (old.postPatch or "") + ''
              substituteInPlace liquidctl/driver/control_hub.py \
                --replace-fail \
                  '_CHANNEL_BYTE_MAP = {0: 0x02, 1: 0x04, 2: 0x06, 3: 0x08, 4: 0x10}' \
                  '_CHANNEL_BYTE_MAP = {0: 0x01, 1: 0x02, 2: 0x04, 3: 0x08, 4: 0x10}'
            '';
          });
        })
      ];
    })
  ];

  # Lets liquidctl talk to the AIO's USB HID interface without sudo.
  services.udev.packages = [ pkgs.liquidctl ];
  # Daemon state lives in /etc/coolercontrol and /var/lib/coolercontrol,
  # both persisted across reboots via preservation (hosts/storm/preservation.nix).
  programs.coolercontrol.enable = true;
}
