{
  mailspring,
  wrapRaiseOrRun,
}:
wrapRaiseOrRun {
  name = "mailspring";
  pkg = mailspring;
  extraArgs = [ "--password-store=gnome-libsecret" ];
  desktopFile = "Mailspring.desktop";
}
