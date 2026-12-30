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
      raiseOrRunArgs ? [ ],
      preExec ? "",
      desktopFile ? null,
      runtimeInputs ? [ ],
    }:
    let
      launcher = writeShellApplication {
        name = "${binName}-launch";
        inherit runtimeInputs;
        text = ''
          ${preExec}
          exec ${pkg}/bin/${binName} ${lib.escapeShellArgs extraArgs} "$@"
        '';
      };
      wrapper = writeShellApplication {
        name = binName;
        text = ''
          if [ "$#" -gt 0 ]; then
            exec ${launcher}/bin/${binName}-launch "$@"
          fi
          exec ${raise-or-run}/bin/raise-or-run ${
            lib.escapeShellArgs (raiseOrRunArgs ++ [ appId ])
          } ${launcher}/bin/${binName}-launch
        '';
      };
    in
    symlinkJoin {
      inherit name;
      paths = [ pkg ];
      meta = pkg.meta or { };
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
