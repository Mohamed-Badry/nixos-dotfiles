{
  lib,
  symlinkJoin,
  writeShellApplication,
  raise-or-run,
}:
{
  mkFocusScript =
    {
      name,
      appId,
      command,
      extraArgs ? [ ],
      preExec ? "",
      runtimeInputs ? [ ],
    }:
    writeShellApplication {
      inherit name runtimeInputs;
      text = ''
        ${preExec}
        exec ${raise-or-run}/bin/raise-or-run ${
          lib.escapeShellArgs (extraArgs ++ [ appId ] ++ command)
        } "$@"
      '';
    };

  wrapRaiseOrRun =
    {
      name,
      pkg,
      binName ? name,
      appId ? binName,
      extraArgs ? [ ],
      preExec ? "",
      desktopFile ? null,
      runtimeInputs ? [ ],
    }:
    let
      wrapper = writeShellApplication {
        name = binName;
        inherit runtimeInputs;
        text = ''
          ${preExec}
          exec ${raise-or-run}/bin/raise-or-run ${lib.escapeShellArg appId} ${pkg}/bin/${binName} ${lib.escapeShellArgs extraArgs} "$@"
        '';
      };
    in
    symlinkJoin {
      inherit name;
      paths = [ pkg ];
      postBuild = ''
        rm -f "$out/bin/${binName}"
        cp "${wrapper}/bin/${binName}" "$out/bin/${binName}"
      ''
      + lib.optionalString (desktopFile != null) ''
        rm -f "$out/share/applications/${desktopFile}"
        cp "${pkg}/share/applications/${desktopFile}" "$out/share/applications/${desktopFile}"
        chmod u+w "$out/share/applications/${desktopFile}"
        sed -i "s|${pkg}/bin/${binName}|$out/bin/${binName}|g" "$out/share/applications/${desktopFile}"
      '';
    };
}
