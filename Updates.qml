import QtQuick
import Quickshell.Io
import "Tuple.js" as Tuple

// Whether there is a newer Tuple. Tuple says so itself, but can be days late,
// so its release server is asked too: only when the card is opened, and at most
// every few hours.
Item {
  id: root
  visible: false

  // The version that is running, and the newer one Tuple knows of.
  property string current: ""
  property string announced: ""
  property bool allowed: true

  property string latest: ""
  readonly property string available: {
    const newest = Tuple.isNewer(announced, latest) || latest === "" ? announced : latest
    return Tuple.isNewer(newest, current) ? newest : ""
  }
  readonly property bool checking: request.running
  property bool failed: false
  property real checkedMs: 0

  function checkIfDue() {
    if (allowed && current !== "" && Date.now() - checkedMs > 6 * 3600 * 1000) check()
  }
  function check() {
    failed = false
    request.running = true
  }

  Process {
    id: request
    command: ["sh", "-c", 'a=$(uname -m); [ "$a" = aarch64 ] && a=arm64; exec curl -fsS --proto =https --max-time 10 --max-filesize 20000'
        + ' -H "Accept: application/tuple.app; version=1" "https://production.tuple.app/latest_version/linux?arch=$a"']
    stdout: StdioCollector { id: answer }
    onExited: code => {
      const version = code === 0 ? Tuple.releaseVersion(answer.text) : ""
      root.failed = version === ""
      if (version === "") return
      root.latest = version
      root.checkedMs = Date.now()
    }
  }
}
