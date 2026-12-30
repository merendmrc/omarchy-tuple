import QtQuick
import qs.Commons

// A small round button with only an icon.
Rectangle {
  id: root
  property string glyph: ""
  signal triggered()
  width: Style.space(32); height: width; radius: width / 2
  color: mouse.containsMouse ? Look.controlHover : Look.raised
  scale: mouse.pressed ? 0.94 : 1
  Behavior on scale { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
  Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
  Glyph { anchors.centerIn: parent; text: root.glyph; opacity: 0.85 }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.triggered()
  }
}
