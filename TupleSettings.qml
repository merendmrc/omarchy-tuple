import QtQuick
import Quickshell.Io
import "Tuple.js" as Tuple

// Tuple's own settings, read and changed through its `settings` and `set`
// commands. Tuple calls those deprecated, so a setting it no longer lists is
// left out rather than shown as something it isn't.
Item {
  id: root
  visible: false

  property var values: ({})
  function has(name) { return values[name] !== undefined }

  function load() { read.running = true }
  function set(name, value) {
    // Shown at once; reading them back corrects it if Tuple refused.
    const next = Object.assign({}, values)
    next[name] = value
    values = next
    write.queue = write.queue.concat([[name, value]])
    write.next()
  }

  Process {
    id: read
    command: ["timeout", "10", "tuple", "settings"]
    stdout: StdioCollector { id: list }
    onExited: if (!write.running) root.values = Tuple.settingValues(list.text)
  }
  Process {
    id: write
    property var queue: []
    function next() {
      if (running || queue.length === 0) return
      command = ["timeout", "10", "tuple", "set"].concat(queue[0])
      queue = queue.slice(1)
      running = true
    }
    onExited: if (queue.length > 0) next(); else root.load()
  }
}
