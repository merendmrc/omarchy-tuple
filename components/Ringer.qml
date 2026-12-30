import QtQuick
import Quickshell.Io

// Plays the ringtone over and over while `active`, with a pause between rings.
Item {
  id: root
  visible: false

  property bool active: false
  property string sound: "/usr/share/sounds/freedesktop/stereo/phone-incoming-call.oga"
  // Stops on its own after this long, in case an invite is never cleared.
  property int maxDuration: 60000

  onActiveChanged: {
    pause.stop()
    player.running = active
    if (active) limit.restart()
    else limit.stop()
  }

  Process {
    id: player
    command: ["pw-play", "--media-role", "Notification", root.sound]
    onExited: if (root.active && limit.running) pause.restart()
  }
  Timer {
    id: pause
    interval: 1000
    onTriggered: if (root.active && limit.running) player.running = true
  }
  Timer {
    id: limit
    interval: root.maxDuration
    onTriggered: { pause.stop(); player.running = false }
  }
}
