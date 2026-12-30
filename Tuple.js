.pragma library

// Pure helpers for the Tuple daemon's data. Everything here comes from the
// network, so it is clipped and validated before it is shown or passed on.

function clip(s, n) {
  s = String(s === undefined || s === null ? "" : s)
  return s.length > n ? s.slice(0, n - 1) + "…" : s
}

function isEmail(s) {
  // The first character can't be a dash, so an address never reads as a flag.
  return /^[^\s@"'`$\\-][^\s@"'`$\\]*@[^\s@"'`$\\]+$/.test(String(s || "")) && String(s).length < 120
}

function isSafeId(s) { return /^[A-Za-z0-9_][A-Za-z0-9_-]{0,79}$/.test(String(s || "")) }

// A personal room is /c/<slug>, a team's is /c/<team>/<room>.
function isRoomUrl(s) {
  s = String(s || "")
  return s.length <= 200 && /^https:\/\/tuple\.app\/c(\/[A-Za-z0-9_][A-Za-z0-9._~-]*){1,2}$/.test(s)
}

// Any https address on a named host: no IP addresses, ports or logins.
function avatarUrl(p) {
  const u = String(p && p.avatar_url || "")
  return u.length <= 1000 && /^https:\/\/([a-z0-9-]+\.)+[a-z]{2,}\/[A-Za-z0-9\/._~%?&=+:@,-]*$/i.test(u) ? u : ""
}

// The ID of the call an invite is for, or "" when it names none.
function inviteCallId(i) {
  const id = i && (i.call_id || i.session_id || (i.call && i.call.id)) || ""
  return isSafeId(id) ? String(id) : ""
}

// Invites that are someone calling, not an email invitation to join Tuple.
function callInvites(list) {
  return (Array.isArray(list) ? list.slice(0, 5) : [])
    .filter(i => i && typeof i === "object" && !i.invitee_email)
}

function initials(name) {
  const parts = String(name || "?").trim().split(/\s+/).filter(x => x)
  const a = parts.length ? parts[0][0] : "?"
  const b = parts.length > 1 ? parts[parts.length - 1][0] : ""
  return (a + b).toUpperCase()
}

// A hue from 0 to 1 that is always the same for the same name.
function hue(name) {
  let h = 0
  for (const ch of String(name || "")) h = (h * 31 + ch.codePointAt(0)) % 360
  return h / 360
}

function personName(p) {
  if (!p) return ""
  return clip(p.full_name || p.name || p.short_name || p.email || "", 40)
}

function shortName(p) {
  if (!p) return ""
  return clip(p.short_name || String(p.full_name || p.name || p.email || "").split(" ")[0], 16)
}

function isConnected(p) {
  const s = String(p.connection_state || "").toLowerCase()
  return s === "" || s === "connected" || s === "joined" || s === "active"
}

// Finds the first person-shaped object (has an email) that is not me,
// searching a bounded depth into an unknown payload such as an invite.
function findOtherPerson(obj, myId, myEmail, depth) {
  depth = depth || 0
  if (!obj || typeof obj !== "object" || depth > 4) return null
  if (!Array.isArray(obj) && typeof obj.email === "string" && obj.email !== myEmail
      && Number(obj.id) !== myId && (obj.full_name || obj.short_name || obj.name))
    return obj
  const keys = Array.isArray(obj) ? obj.map((_, i) => i).slice(0, 20) : Object.keys(obj).slice(0, 40)
  for (const k of keys) {
    const found = findOtherPerson(obj[k], myId, myEmail, depth + 1)
    if (found) return found
  }
  return null
}

function statusRank(s) { return s === "online" ? 0 : s === "busy" ? 1 : 2 }

function contactList(list) {
  return (Array.isArray(list) ? list.slice(0, 200) : [])
    .filter(c => c && isEmail(c.email) && c.is_agent !== true)
    .map(c => ({
      name: personName(c),
      email: String(c.email),
      avatar: avatarUrl(c),
      status: ["online", "busy", "offline"].indexOf(c.status) >= 0 ? c.status : "offline",
      idle: c.idle === true
    }))
    .sort((a, b) => statusRank(a.status) - statusRank(b.status) || a.name.localeCompare(b.name))
}

// Applies a contacts update, sent as added/changed/removed deltas.
function mergeContacts(current, delta) {
  const array = x => Array.isArray(x) ? x : []
  const removed = array(delta.contacts_removed).map(x => Number(typeof x === "object" && x ? x.id : x))
  const list = array(current).filter(c => c && removed.indexOf(Number(c.id)) < 0)
  for (const a of array(delta.contacts_added))
    if (a && typeof a === "object" && !list.some(c => Number(c.id) === Number(a.id))) list.push(a)
  for (const ch of array(delta.contacts_changed)) {
    if (!ch || typeof ch !== "object") continue
    const i = list.findIndex(c => Number(c.id) === Number(ch.id))
    if (i >= 0) list[i] = Object.assign({}, list[i], ch)
  }
  return list.slice(0, 200)
}

function duration(ms) {
  const s = Math.max(0, Math.floor(ms / 1000))
  const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), sec = s % 60
  const pad = n => (n < 10 ? "0" : "") + n
  return (h > 0 ? h + ":" + pad(m) : m) + ":" + pad(sec)
}

// ---- Versions -----------------------------------------------------------------
// Tuple's versions are the day they came out and a counter: v2026_12_21.0.
function versionParts(v) {
  const m = /^v(\d{4})_(\d{2})_(\d{2})\.(\d{1,4})$/.exec(String(v || ""))
  return m ? m.slice(1).map(Number) : null
}

function isNewer(candidate, current) {
  const a = versionParts(candidate), b = versionParts(current)
  if (!a || !b) return false
  for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) return a[i] > b[i]
  return false
}

function versionDate(v) {
  const p = versionParts(v)
  return p ? new Date(p[0], p[1] - 1, p[2]) : null
}

// The version in the release server's answer, or "".
function releaseVersion(text) {
  try {
    const v = JSON.parse(String(text).slice(0, 20000)).version
    return versionParts(v) ? String(v) : ""
  } catch (e) { return "" }
}

// ---- Signing in ----------------------------------------------------------------
// The sign-in page in what `tuple login` prints.
function loginUrl(text) {
  const m = /https:\/\/production\.tuple\.app\/start\?[A-Za-z0-9._~%&=+-]+/.exec(String(text || "").slice(0, 4000))
  return m ? m[0] : ""
}

// What someone copied, when it can be an authorization code. No spaces, not an
// address, and no leading dash, so it never reads as a flag.
function authCode(text) {
  const s = String(text || "").trim()
  return /^[A-Za-z0-9_][A-Za-z0-9._~+\/=-]{5,599}$/.test(s) && !/^https?:/i.test(s) ? s : ""
}

function isInviteUrl(s) {
  s = String(s || "")
  return s.length <= 300 && /^https:\/\/production\.tuple\.app\/onboarding\/[A-Za-z0-9_\/-]+$/.test(s)
}

// ---- Settings -------------------------------------------------------------------
// `tuple settings` prints a "name | value | description" line for each.
function settingValues(text) {
  const values = {}
  for (const line of String(text || "").slice(0, 20000).split("\n")) {
    const cells = line.split("|").map(c => c.trim())
    if (cells.length >= 3 && /^[a-z][a-z-]{1,39}$/.test(cells[0])) values[cells[0]] = cells[1]
  }
  return values
}
