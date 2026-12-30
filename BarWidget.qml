import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Ui
import "components"

BarWidget {
  id: root
  moduleName: "merendmrc.tuple"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  function close() { popupOpen = false }

  Translations { id: tr; directory: Qt.resolvedUrl("i18n") }

  TupleClient {
    id: tuple
    strings: tr
    cardOpen: root.popupOpen
    onPhaseChanged: {
      const front = phase === "incoming" && root.isFrontWidget()
      if (front) root.popupOpen = true
      ringer.active = front
    }
    // No ringtone over the call you are in: the card alone says it.
    onWaitingCallIdChanged: if (waitingCallId !== "" && root.isFrontWidget()) root.popupOpen = true
  }

  // Only the copy that opens the card rings, so several monitors ring once.
  Ringer { id: ringer }

  // Whether this is the copy that should open for an incoming call: the one on
  // the focused monitor, or the first when that monitor has no bar. Cards open
  // on two monitors take the focus from each other and both close.
  readonly property string screenName: QsWindow.window && QsWindow.window.screen ? QsWindow.window.screen.name : ""
  function isFrontWidget() {
    const all = bar && typeof bar.moduleWidgets === "function" ? bar.moduleWidgets(moduleName) : []
    if (all.length < 2) return true
    const focused = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
    let front = all[0]
    for (let i = 0; i < all.length; i++)
      if (all[i] && all[i].screenName === focused) { front = all[i]; break }
    return front === root
  }

  // ---- Going offline and back -----------------------------------------------
  // pauseClient and resumeClient run on every monitor's copy of the widget.
  function pauseClient() { tuple.pause() }
  function resumeClient() { tuple.resume() }
  function goOffline() {
    if (!tuple.canToggleOnline) return
    broadcast("pauseClient")
    tuple.stopDaemon()
  }
  function goOnline() {
    tuple.clearOfflineFlag()
    broadcast("resumeClient")
  }

  // ---- Bar button -----------------------------------------------------------
  readonly property string glyph: tuple.phase === "offline" ? "\u{F0DEF}"
      : tuple.phase === "incoming" ? "\u{F11AB}"
      : tuple.phase === "outgoing" ? "\u{F03FB}"
      : tuple.phase === "connecting" ? "\u{F1995}"
      : tuple.phase === "call" ? (tuple.muted ? "\u{F036D}" : "\u{F03F6}")
      : "\u{F03F2}"
  readonly property bool ringing: tuple.phase === "incoming" || tuple.phase === "outgoing" || tuple.phase === "connecting"
  readonly property color phaseColor: tuple.phase === "incoming" ? Signals.red
      : tuple.phase === "outgoing" || tuple.phase === "connecting" ? Signals.amber
      : tuple.phase === "call" ? Signals.green
      : Qt.alpha(Signals.fg, 0.6)

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.glyph + (tuple.phase !== "idle" && tuple.phase !== "offline" && tuple.peerShort ? " " + tuple.peerShort : "")
    active: tuple.phase === "incoming" || tuple.phase === "call"
    dimmed: tuple.phase === "offline"
    tooltipText: tuple.phase === "incoming" ? tr.t("status.incoming").arg(tuple.peerName)
        : tuple.phase === "outgoing" ? tr.t("status.outgoing").arg(tuple.peerName)
        : tuple.phase === "connecting" ? tr.t("status.connecting")
        : tuple.phase === "call" ? tr.t("status.call").arg(tuple.peerName)
        : tuple.phase === "offline" ? (tuple.wantOffline ? tr.t("status.youOff") : tr.t("status.offline"))
        : tr.tn("tooltip.online", tuple.onlineCount).arg(tuple.onlineCount)
    onPressed: function(mouseButton) { root.popupOpen = !root.popupOpen }

    SequentialAnimation on opacity {
      running: root.ringing
      loops: Animation.Infinite
      alwaysRunToEnd: true
      NumberAnimation { to: 0.35; duration: Style.duration(600); easing.type: Easing.InOutSine }
      NumberAnimation { to: 1; duration: Style.duration(600); easing.type: Easing.InOutSine }
    }
  }

  CallCard {
    widget: root
    client: tuple
    strings: tr
  }
}
