pragma Singleton
import QtQuick
import qs.Commons as Commons

// Presence and call state are signals people read at a glance, so they use
// fixed green / amber / red rather than the theme's palette, which may be
// monochrome.
QtObject {
  readonly property color green: "#3fb950"
  readonly property color amber: "#e3a33b"
  readonly property color red: "#e5534b"
  readonly property color fg: Commons.Color.popups.text

  function statusColor(s) {
    return s === "online" ? green : s === "busy" ? amber : Qt.alpha(fg, 0.35)
  }
}
