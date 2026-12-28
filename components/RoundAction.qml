import QtQuick
import qs.Commons
import qs.Commons as Commons

Item {
  id: ra
  property string glyph: ""
  property string label: ""
  property color tint: Signals.fg
  property bool filled: false
  signal triggered()
  width: Style.space(58)
  height: circle.height + Style.space(4) + caption.implicitHeight

  Rectangle {
    id: circle
    width: Style.space(40); height: width; radius: width / 2
    anchors.horizontalCenter: parent.horizontalCenter
    color: ra.filled ? ra.tint : (raMouse.containsMouse ? Qt.alpha(ra.tint, 0.22) : Qt.alpha(ra.tint, 0.12))
    scale: raMouse.pressed ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: ra.glyph
      font.family: Style.font.family
      font.pixelSize: Style.font.iconLarge
      color: ra.filled ? Commons.Color.popups.background : ra.tint
    }
  }
  Label {
    id: caption
    anchors.top: circle.bottom; anchors.topMargin: Style.space(4)
    anchors.horizontalCenter: parent.horizontalCenter
    text: ra.label
    font.pixelSize: Style.font.caption
    opacity: 0.75
  }
  MouseArea {
    id: raMouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: ra.triggered()
  }
}
