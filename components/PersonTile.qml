import QtQuick
import qs.Commons

// Someone online, as a tile: name, face, status and what a click does.
Item {
  id: root
  property string name: ""
  property string source: ""
  property string status: ""
  property string statusText: ""
  property bool away: false
  property string actionGlyph: ""
  property string actionLabel: ""
  property color actionFill: Signals.greenFill
  signal triggered()
  readonly property bool hot: mouse.containsMouse && actionGlyph !== ""
  height: Style.space(146)
  scale: mouse.pressed ? 0.98 : 1
  Behavior on scale { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }

  Poster { anchors.fill: parent; name: root.name; source: root.source; hovered: root.hot }

  Label {
    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
    anchors.margins: Style.space(12)
    text: root.name
    color: "white"
    font.weight: Font.DemiBold
  }
  Avatar {
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: -Style.space(1)
    size: Style.space(56)
    name: root.name
    source: root.source
    opacity: root.away ? 0.6 : 1
  }
  Row {
    anchors.left: parent.left; anchors.leftMargin: Style.space(12)
    anchors.right: action.left; anchors.rightMargin: Style.space(6)
    anchors.verticalCenter: action.verticalCenter
    spacing: Style.space(6)
    Rectangle {
      id: dot
      anchors.verticalCenter: parent.verticalCenter
      width: Style.space(7); height: width; radius: width / 2
      color: root.away ? "transparent" : Signals.statusColor(root.status)
      border.width: root.away ? 2 : 0
      border.color: Signals.statusColor(root.status)
    }
    Label {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.min(implicitWidth, parent.width - dot.width - parent.spacing)
      text: root.hot ? root.actionLabel : root.statusText
      color: "white"
      font.pixelSize: Look.small
      font.weight: root.hot ? Font.DemiBold : Font.Normal
      opacity: root.hot ? 1 : 0.8
    }
  }
  Rectangle {
    id: action
    anchors.right: parent.right; anchors.bottom: parent.bottom
    anchors.margins: Style.space(8)
    width: Style.space(32); height: width; radius: width / 2
    opacity: root.actionGlyph !== "" ? 1 : 0
    color: root.hot ? root.actionFill : "#38ffffff"
    Behavior on color { ColorAnimation { duration: Style.duration(150); easing.type: Easing.OutCubic } }
    Glyph { anchors.centerIn: parent; text: root.actionGlyph; color: "white"; font.pixelSize: Look.text }
  }
  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    enabled: root.actionGlyph !== ""
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: root.triggered()
  }
}
