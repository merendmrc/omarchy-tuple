import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import "Tuple.js" as Tuple

// The Tuple daemon as QML properties: follows its state through the `tuple`
// command, works out what phase the call is in, and runs call commands.
Item {
  id: root
  visible: false

  // The plugin's Translations.
  required property var strings
  // Whether the card is showing; the call timer only ticks while it is.
  property bool cardOpen: false

  // ---- Live data -----------------------------------------------------------
  // Two event streams from the Tuple daemon: the normalized summary (call view)
  // and the raw state (contacts, rooms, invites, missed calls).
  property var summary: null
  property var raw: null
  readonly property bool reachable: summary !== null
  readonly property bool connected: reachable && summary.connection
      && summary.connection.websocket_state === "connected"

  readonly property int myId: summary && summary.user ? Number(summary.user.id) : -1
  readonly property string myEmail: summary && summary.user ? String(summary.user.email || "") : ""

  function contactFor(p) {
    if (!p) return null
    for (const c of contacts) if (c.email === String(p.email || "")) return c
    return null
  }

  // ---- Call --------------------------------------------------------------
  readonly property var call: summary && summary.call && typeof summary.call === "object" ? summary.call : null
  readonly property string callState: call ? String(call.state || "").toLowerCase() : ""
  readonly property var participants: call && Array.isArray(call.participants)
      ? call.participants.slice(0, 20).filter(p => p && typeof p === "object") : []
  readonly property var others: participants.filter(p => Number(p.id) !== root.myId && String(p.email || "") !== root.myEmail)
  readonly property var connectedOthers: others.filter(p => Tuple.isConnected(p))
  readonly property var invites: Tuple.callInvites(raw ? raw.invites : null)
  readonly property var invitePerson: invites.length > 0 ? Tuple.findOtherPerson(invites[0], root.myId, root.myEmail) : null
  // The call that is ringing, so that answering or declining late can't act on
  // another one. Empty when Tuple doesn't say; commands then use its "current".
  readonly property string ringingCallId: {
    if (phase !== "incoming") return ""
    if (invites.length > 0) return Tuple.inviteCallId(invites[0])
    return call && Tuple.isSafeId(call.id) ? String(call.id) : ""
  }
  // Someone else calling during a call. Only with an ID of its own: without
  // one, declining would hang up the call you are in.
  readonly property var waiting: {
    if (phase !== "call" && phase !== "connecting" && phase !== "outgoing") return null
    const current = call ? String(call.id || "") : ""
    for (const i of invites) {
      const id = Tuple.inviteCallId(i)
      if (id !== "" && id !== current)
        return { id: id, person: Tuple.findOtherPerson(i, root.myId, root.myEmail) }
    }
    return null
  }
  readonly property string waitingCallId: waiting ? waiting.id : ""

  // offline | idle | incoming | outgoing | connecting | call
  readonly property string phase: {
    if (!reachable) return "offline"
    const inCall = summary.in_call === true
    if (/ring|incoming|invit/.test(callState)) return "incoming"
    if (invites.length > 0 && connectedOthers.length === 0) return "incoming"
    if (call || inCall) {
      // Our own media link: "signaling" until it connects.
      const local = liveCall && liveCall.local ? String(liveCall.local.connection_state || "") : ""
      if (local !== "" && local !== "connected") return "connecting"
      if (/calling|outgoing|dial|pending/.test(callState)) return "outgoing"
      if (others.length > 0 && connectedOthers.length === 0) return "outgoing"
      return "call"
    }
    return "idle"
  }
  readonly property bool muted: call ? call.muted === true : false
  readonly property bool sharing: call ? call.sharing === true : false

  readonly property var peer: phase === "incoming" ? (invitePerson || others[0] || null)
      : (connectedOthers[0] || others[0] || null)
  readonly property string peerName: {
    if (phase === "incoming") return peer ? Tuple.personName(peer) : strings.t("someone")
    const list = phase === "call" ? (connectedOthers.length ? connectedOthers : others) : others
    if (list.length === 0) return ""
    if (list.length === 1) return Tuple.personName(list[0])
    return strings.t("names.many").arg(Tuple.shortName(list[0])).arg(list.length - 1)
  }
  readonly property string peerShort: peer ? Tuple.shortName(peer) : ""

  // Call duration: the call's own start time when it has one, otherwise when
  // this widget first saw it connected.
  property real callStartMs: 0
  property real nowMs: Date.now()
  onPhaseChanged: {
    if (phase === "call") {
      const t = call && call.started_at ? Date.parse(call.started_at) : NaN
      callStartMs = isFinite(t) ? t : Date.now()
    } else {
      callStartMs = 0
    }
    nowMs = Date.now()
  }
  Timer {
    interval: 1000; repeat: true
    running: root.phase === "call" && root.cardOpen
    onTriggered: root.nowMs = Date.now()
  }

  // ---- Contacts, rooms, missed calls ---------------------------------------
  readonly property var contacts: Tuple.contactList(raw ? raw.contacts : null)
  readonly property var onlineContacts: contacts.filter(c => c.status !== "offline")
  readonly property var offlineContacts: contacts.filter(c => c.status === "offline")
  readonly property int onlineCount: onlineContacts.length

  readonly property var rooms: {
    const r = raw && raw.rooms ? raw.rooms : {}
    const all = [].concat(Array.isArray(r.personal) ? r.personal.slice(0, 3).map(x => ({ x: x, personal: true })) : [],
                          Array.isArray(r.team) ? r.team.slice(0, 10).map(x => ({ x: x, personal: false })) : [])
    return all
      .filter(o => o.x && Tuple.isRoomUrl(o.x.http_value))
      .map(o => {
        const members = Array.isArray(o.x.members) ? o.x.members.slice(0, 12) : []
        return {
          name: o.personal ? strings.t("room.mine") : Tuple.clip(o.x.name || o.x.slug, 30),
          url: String(o.x.http_value),
          personal: o.personal,
          people: members.map(m => Tuple.shortName(m.user || m)).filter(n => n !== "")
        }
      })
  }

  function relativeTime(iso) {
    const t = Date.parse(iso)
    if (!isFinite(t)) return ""
    const min = Math.round((Date.now() - t) / 60000)
    if (min < 1) return strings.t("time.now")
    if (min < 60) return strings.tn("time.min", min).arg(min)
    const h = Math.round(min / 60)
    if (h < 24) return strings.tn("time.hour", h).arg(h)
    return Qt.locale(Commons.I18n.formatLocale).toString(new Date(t), "d MMM HH:mm")
  }
  readonly property var missed: {
    const list = raw && Array.isArray(raw.missed_calls) ? raw.missed_calls.slice(0, 5) : []
    return list.map(m => {
      const p = Tuple.findOtherPerson(m, root.myId, root.myEmail)
      return { name: p ? Tuple.personName(p) : strings.t("someone"),
               email: p && Tuple.isEmail(p.email) ? String(p.email) : "",
               avatar: Tuple.avatarUrl(p),
               when: relativeTime(m.created_at || m.missed_at || m.started_at || m.at || "") }
    })
  }

  // ---- Commands -------------------------------------------------------------
  // Detached so call start/join (which wait for the callee) never block the bar.
  function run(args) { Quickshell.execDetached(["setsid", "-f"].concat(args)) }
  function callPerson(email) { if (Tuple.isEmail(email)) run(["tuple", "call", "start", email]) }
  function joinPerson(email) { if (Tuple.isEmail(email)) run(["tuple", "call", "join", "--switch", email]) }
  function accept(callId) { run(["tuple", "call", "accept"].concat(callId ? ["--call", callId] : [])) }
  // Tuple has no decline command: leaving a call that is ringing declines it.
  function decline(callId) { run(["tuple", "call", "leave"].concat(callId ? ["--call", callId] : [])) }
  function hangUp() { run(["tuple", "call", "leave"]) }

  // ---- Streams --------------------------------------------------------------
  // The raw stream sends one full "state" snapshot, then typed updates:
  // "contacts" as added/changed/removed deltas, "rooms" and "current_call" as
  // whole values. Each update copies the object so bindings see the change.
  property var liveCall: null
  function applyRaw(line) {
    let o
    try { o = JSON.parse(line) } catch (e) { return }
    if (!o || typeof o !== "object") return
    const t = o.type, d = o.data
    if (t === "state" && d && typeof d === "object") {
      raw = d
      liveCall = d.current_call || null
      return
    }
    if (!raw) return
    const next = Object.assign({}, raw)
    if (t === "contacts" && d && typeof d === "object") {
      next.contacts = Tuple.mergeContacts(next.contacts, d)
    } else if (t === "rooms" && d && typeof d === "object") {
      next.rooms = d
    } else if (t === "current_call") {
      liveCall = d && typeof d === "object" ? d : null
      return
    } else if (t === "invites" && Array.isArray(d)) {
      next.invites = d
    } else if (t === "missed_calls" && Array.isArray(d)) {
      next.missed_calls = d
    } else {
      return
    }
    raw = next
  }

  function parseLine(line) {
    try {
      const o = JSON.parse(line)
      return o && o.type === "state" && o.data ? o.data : o
    } catch (e) { return null }
  }

  // ---- Appear offline --------------------------------------------------------
  // Tuple has no "appear offline" setting: you are offline to your contacts
  // when its daemon is not running. Any tuple command, `state follow`
  // included, starts the daemon again, so going offline stops following too,
  // and the choice is kept in a file so a shell restart does not bring you
  // back online.
  property bool wantOffline: false
  property bool prefsLoaded: false
  readonly property string offlineFlag: {
    const base = Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")
    return base + "/omarchy-tuple/offline"
  }
  readonly property bool canToggleOnline: phase === "idle" || phase === "offline"

  // Every monitor's bar has its own copy of the widget, each following the
  // daemon. BarWidget calls pause() and resume() on all of them, or one left
  // following would bring you back online; the commands run once.
  function pause() {
    wantOffline = true
    restart.stop()
    probe.running = false
    summaryProc.running = false
    rawProc.running = false
    summary = null
    raw = null
    liveCall = null
  }
  function resume() {
    wantOffline = false
    follow()
  }
  // Starts the daemon too when it isn't running.
  function follow() {
    summaryProc.running = true
    rawProc.running = true
  }
  function stopDaemon() {
    run(["sh", "-c", 'mkdir -p "$(dirname "$1")" && : > "$1"', "sh", offlineFlag])
    run(["tuple", "stop"])
  }
  function clearOfflineFlag() { run(["rm", "-f", offlineFlag]) }

  Process {
    id: prefsProc
    running: true
    command: ["test", "-e", root.offlineFlag]
    onExited: code => {
      root.wantOffline = code === 0
      root.prefsLoaded = true
      if (!root.wantOffline) root.follow()
    }
  }

  Process {
    id: summaryProc
    running: false
    command: ["tuple", "state", "follow", "--format", "json"]
    onExited: { root.summary = null; if (!root.wantOffline) restart.restart() }
    stdout: SplitParser {
      onRead: line => {
        const d = root.parseLine(line)
        if (d && typeof d === "object" && "in_call" in d) root.summary = d
      }
    }
  }

  Process {
    id: rawProc
    running: false
    command: ["tuple", "state", "follow", "--raw", "--format", "json"]
    onExited: { if (!root.wantOffline) restart.restart() }
    stdout: SplitParser {
      onRead: line => {
        if (line.length > 4000000) return
        root.applyRaw(line)
      }
    }
  }

  // The daemon was stopped or is restarting. Following would start it, against
  // the wish of someone who just stopped it, so wait until it is back. Its
  // socket file outlives it; what tells is whether anything listens there.
  Timer {
    id: restart
    interval: 5000
    onTriggered: if (!root.wantOffline) probe.running = true
  }
  Process {
    id: probe
    running: false
    command: ["sh", "-c", '[ -n "$(ss -xlH src "$1")" ]', "sh", Quickshell.env("XDG_RUNTIME_DIR") + "/tuple-0"]
    onExited: code => {
      if (root.wantOffline) return
      if (code === 0) root.follow()
      else restart.restart()
    }
  }
}
