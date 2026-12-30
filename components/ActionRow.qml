import QtQuick
import qs.Commons

// A row that does something when clicked. `doneText` shows for a moment
// afterwards; with `confirmText`, the first click only asks.
Rectangle {
  id: root
  property string glyph: ""
  property string title: ""
  property color tint: Look.fg
  property string doneText: ""
  property string confirmText: ""
  property bool usable: true
  signal triggered()
  readonly property bool done: doneTimer.running
  readonly property bool asking: confirmTimer.running
  width: parent ? parent.width : 0
  height: Style.space(46)
  radius: Look.radius - Style.space(4)
  opacity: usable ? 1 : 0.4
  color: mouse.containsMouse && usable ? Look.hover : Qt.alpha(Look.hover, 0)
  Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }

  Rectangle {
    id: icon
    anchors.left: parent.left; anchors.leftMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    width: Style.space(30); height: width; radius: width / 2
    color: root.done ? Signals.greenFill : root.asking ? Signals.redFill : Look.control
    Behavior on color { ColorAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
    Glyph {
      anchors.centerIn: parent
      text: root.done ? "\u{F012C}" : root.glyph
      font.pixelSize: Look.text
      color: root.done || root.asking ? "white" : root.tint
    }
  }
  Label {
    anchors.left: icon.right; anchors.leftMargin: Style.space(12)
    anchors.right: parent.right; anchors.rightMargin: Style.space(10)
    anchors.verticalCenter: parent.verticalCenter
    text: root.done ? root.doneText : root.asking ? root.confirmText : root.title
    color: root.asking ? Signals.red : root.tint
  }
  Timer { id: doneTimer; interval: 1600 }
  Timer { id: confirmTimer; interval: 4000 }
  MouseArea {
    id: mouse
    anchors.fill: parent
    enabled: root.usable
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: {
      if (root.confirmText !== "" && !root.asking) {
        confirmTimer.restart()
        return
      }
      confirmTimer.stop()
      if (root.doneText !== "") doneTimer.restart()
      root.triggered()
    }
  }
}
