// OpenCode v2 TUI plugin for zellij-attention + off-window Noctalia alerts
import { execFile } from "node:child_process";

function notify(state, summary) {
  try {
    execFile("zellij-agent", ["notify", state, "opencode", summary, process.cwd()], {
      timeout: 3000,
    }, () => {}).unref?.();
  } catch {
    // Never interrupt OpenCode if zellij-agent is unavailable
  }
}

async function tui(api) {
  const active = new Set();
  const blockers = new Set();

  const subs = [
    "session.status",
    "session.idle",
    "session.error",
    "permission.asked",
    "permission.replied",
    "question.asked",
    "question.replied",
    "question.rejected",
  ].map((type) =>
    api.event.on(type, (event) => {
      const p = event?.properties ?? {};
      const id = p.sessionID ?? p.info?.id;

      if (type === "session.status") {
        const s = typeof p.status === "string" ? p.status : p.status?.type;
        if (s === "busy" || s === "retry") {
          if (id) active.add(id);
        } else if (s === "idle") {
          const wasActive = id ? active.delete(id) : active.size > 0;
          if (wasActive && active.size === 0 && blockers.size === 0) {
            notify("completed", "OpenCode finished");
          }
        }
      } else if (type === "session.idle") {
        const wasActive = id ? active.delete(id) : active.size > 0;
        if (wasActive && active.size === 0 && blockers.size === 0) {
          notify("completed", "OpenCode finished");
        }
      } else if (type === "permission.asked") {
        if (p.id) blockers.add(`perm:${p.id}`);
        notify("waiting", "OpenCode needs permission");
      } else if (type === "question.asked") {
        if (p.id) blockers.add(`q:${p.id}`);
        notify("waiting", "OpenCode has a question");
      } else if (type === "permission.replied") {
        if (p.requestID) blockers.delete(`perm:${p.requestID}`);
      } else if (type === "question.replied" || type === "question.rejected") {
        if (p.requestID) blockers.delete(`q:${p.requestID}`);
      } else if (type === "session.error" && p.error?.name !== "MessageAbortedError") {
        if (id) active.delete(id);
        notify("waiting", "OpenCode hit an error");
      }
    }),
  );

  api.lifecycle?.onDispose?.(() => subs.forEach((unsub) => unsub?.()));
}

export default {
  id: "dotfiles.zellij-agent",
  tui,
};
