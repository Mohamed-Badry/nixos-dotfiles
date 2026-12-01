_: {
  my.hardware.asus.enable = true;

  services.asusd = {
    enable = true;
  };

  # Blacklist troublesome MediaTek Wi-Fi kernel module
  boot.blacklistedKernelModules = [ "mt7921e" ];

  services.udev.extraHwdb = ''
    evdev:name:Asus WMI hotkeys:dmi:bvn*:bvr*:bd*:svnASUS*:pn*:*
      KEYBOARD_KEY_b2=kbdillumdown
      KEYBOARD_KEY_00b2=kbdillumdown
      KEYBOARD_KEY_b3=kbdillumup
      KEYBOARD_KEY_00b3=kbdillumup
  '';

  # Fix ALC256 combo jack headset microphone on ASUS FX506HC: pass model to both
  # HDA slots (Card 0 is HDA NVidia HDMI, Card 1 is HDA Intel PCH ALC256) so the
  # Realtek codec actually receives the fixup, and disable power-save pops.
  boot.extraModprobeConfig = "options snd-hda-intel model=alc256-asus-headset,alc256-asus-headset power_save=0";
}
