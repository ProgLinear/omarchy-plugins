.pragma library

// Session the old Super+Alt+Return opened when nothing was running.
var DEFAULT_SESSION = "Work"
var MAX_SESSIONS = 200
var MAX_NAME = 120

// Fields of `tmux list-sessions -F`, tab separated.
var LIST_FORMAT = "#{session_name}\t#{session_windows}\t#{session_attached}\t#{session_activity}"

function parseSessions(raw) {
  var out = []
  var lines = String(raw || "").split("\n")
  for (var i = 0; i < lines.length && out.length < MAX_SESSIONS; i++) {
    var parts = lines[i].split("\t")
    if (parts.length < 4) continue
    var name = parts[0]
    if (name === "" || name.length > MAX_NAME) continue
    out.push({
      name: name,
      windows: Math.max(0, parseInt(parts[1], 10) || 0),
      attached: (parseInt(parts[2], 10) || 0) > 0,
      activity: parseInt(parts[3], 10) || 0
    })
  }
  out.sort(function(a, b) { return b.activity - a.activity })
  return out
}

// Rows shown in the picker: the default session first (attach or create),
// then every other running session by most recent activity, then a fresh one.
function buildRows(sessions) {
  var rows = []
  var defaultSession = null
  var others = []
  for (var i = 0; i < sessions.length; i++) {
    if (sessions[i].name === DEFAULT_SESSION) defaultSession = sessions[i]
    else others.push(sessions[i])
  }
  rows.push({
    kind: "default",
    name: DEFAULT_SESSION,
    running: defaultSession !== null,
    windows: defaultSession ? defaultSession.windows : 0,
    attached: defaultSession ? defaultSession.attached : false
  })
  for (var j = 0; j < others.length; j++) {
    rows.push({ kind: "session", name: others[j].name, running: true, windows: others[j].windows, attached: others[j].attached })
  }
  rows.push({ kind: "new", name: "", running: false, windows: 0, attached: false })
  return rows
}

// argv for the terminal; names go in as arguments, never through a shell.
// "=" makes tmux match the session name exactly instead of by prefix.
function commandFor(row) {
  if (!row) return null
  if (row.kind === "default") return ["tmux", "new-session", "-A", "-s", DEFAULT_SESSION]
  if (row.kind === "session") return ["tmux", "attach-session", "-t", "=" + row.name]
  if (row.kind === "new") return ["tmux", "new-session"]
  return null
}
