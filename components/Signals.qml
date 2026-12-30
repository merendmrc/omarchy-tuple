pragma Singleton
import QtQuick

// Presence and call state are signals people read at a glance, so they use
// fixed green / amber / red rather than the theme's palette, which may be
// monochrome.
QtObject {
  readonly property color green: "#30d158"
  readonly property color amber: "#ff9f0a"
  readonly property color red: "#ff453a"
  // Deeper, so a white icon reads on them.
  readonly property color greenFill: "#26ab47"
  readonly property color redFill: "#f23b30"

  function statusColor(s) {
    return s === "online" ? green : s === "busy" ? amber : Look.mix(0.4)
  }
}
