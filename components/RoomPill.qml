import QtQuick
import qs.Commons
import qs.Commons as Commons

// A room as a capsule: its icon lights up when someone is in it, and what a
// click does shows on hover.
Rectangle {
  id: root
  property string glyph: ""
  property string title: ""
  property string subtitle: ""
  property string actionLabel: ""
  property bool busy: false
  signal triggered()
  height: Style.space(54)
  radius: height / 2
  color: mouse.containsMouse ? Look.hover : Look.raised
  scale: mouse.pressed ? 0.98 : 1
  Behavior on scale { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
  Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }

  Rectangle {
    id: icon
    anchors.left: parent.left; anchors.leftMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    width: parent.height - Style.space(16); height: width; radius: width / 2
    color: mouse.containsMouse ? Commons.Color.accent : root.busy ? Signals.greenFill : Look.control
    Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
    Glyph {
      anchors.centerIn: parent
      text: mouse.containsMouse ? "\u{F0342}" : root.glyph
      color: mouse.containsMouse ? Look.onColor(Commons.Color.accent) : root.busy ? "white" : Look.fg
    }
  }
  Column {
    anchors.left: icon.right; anchors.leftMargin: Style.space(9)
    anchors.right: parent.right; anchors.rightMargin: Style.space(10)
    anchors.verticalCenter: parent.verticalCenter
    Label { width: parent.width; text: root.title; font.weight: Font.DemiBold }
    Label {
      width: parent.width
      text: mouse.containsMouse ? root.actionLabel : root.subtitle
      font.pixelSize: Look.small
      opacity: 0.6
    }
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.triggered()
  }
}
