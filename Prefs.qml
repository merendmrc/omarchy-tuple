import QtQuick
import Quickshell
import Quickshell.Io

// The plugin's own settings, kept in a file that every monitor's copy of the
// widget follows.
Item {
  id: root
  visible: false

  required property string directory

  readonly property bool ring: adapter.ring
  readonly property bool quiet: adapter.quiet
  readonly property bool showOffline: adapter.showOffline
  readonly property bool checkUpdates: adapter.checkUpdates
  // The version someone chose not to be asked about again.
  readonly property string skippedVersion: adapter.skippedVersion

  function set(name, value) {
    adapter[name] = value
    file.writeAdapter()
  }

  FileView {
    id: file
    path: root.directory + "/settings.json"
    watchChanges: true
    blockLoading: true
    printErrors: false
    onFileChanged: reload()

    JsonAdapter {
      id: adapter
      property bool ring: true
      property bool quiet: false
      property bool showOffline: true
      property bool checkUpdates: true
      property string skippedVersion: ""
    }
  }
}
