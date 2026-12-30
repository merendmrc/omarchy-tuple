import QtQuick
import qs.Commons
import qs.Commons as Commons

// A capsule button for the one thing to do now.
Rectangle {
  id: root
  property string label: ""
  property color fill: Commons.Color.accent
  signal triggered()
  implicitWidth: caption.implicitWidth + Style.space(44)
  height: Style.space(42)
  radius: height / 2
  color: mouse.containsMouse ? Qt.lighter(fill, 1.12) : fill
  scale: mouse.pressed ? 0.97 : 1
  Behavior on scale { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
  Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }

  Label {
    id: caption
    anchors.centerIn: parent
    text: root.label
    font.weight: Font.DemiBold
    color: Look.onColor(root.fill)
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.triggered()
  }
}
