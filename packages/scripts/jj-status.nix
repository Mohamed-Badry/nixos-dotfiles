{
  writeShellApplication,
  jujutsu,
}:
writeShellApplication {
  name = "jj-status";
  runtimeInputs = [ jujutsu ];
  text = ''
    exec 2>/dev/null
    jj root >/dev/null || exit 0
    jj --no-pager log -r @ --no-graph --ignore-working-copy -T 'coalesce(bookmarks, change_id.shortest(8)) ++ if(empty, "", "*") ++ if(conflict, "!")' || true
  '';
}
