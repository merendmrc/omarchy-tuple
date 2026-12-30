import QtQuick
import qs.Commons

// A round call button, for use on a Poster, with its name below when it has
// one. `lit` turns it white, for something that is switched on.
Item {
  id: root
  property string glyph: ""
  property string label: ""
  property bool lit: false
  property color fill: lit ? "#ffffff" : "#33ffffff"
  property real size: Style.space(54)
  signal triggered()
  width: label !== "" ? Style.space(100) : size
  height: circle.height + (label !== "" ? Style.space(6) + caption.implicitHeight : 0)

  Rectangle {
    id: circle
    width: root.size; height: width; radius: width / 2
    anchors.horizontalCenter: parent.horizontalCenter
    color: root.fill
    scale: mouse.pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
    Rectangle {
      anchors.fill: parent
      radius: width / 2
      color: root.lit ? "black" : "white"
      opacity: mouse.containsMouse ? 0.12 : 0
      Behavior on opacity { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
    }
    Glyph {
      anchors.centerIn: parent
      text: root.glyph
      font.pixelSize: Math.round(root.size * 0.42)
      color: root.lit ? "#1c1c1e" : "white"
    }
  }
  Label {
    id: caption
    visible: root.label !== ""
    anchors.top: circle.bottom; anchors.topMargin: Style.space(6)
    width: parent.width
    horizontalAlignment: Text.AlignHCenter
    text: root.label
    color: "white"
    font.pixelSize: Look.small
    opacity: 0.85
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.triggered()
  }
}
