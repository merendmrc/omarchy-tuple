import QtQuick
import qs.Commons

// A person's row: leading item, two lines of text, and an action whose name
// shows on hover.
Rectangle {
  id: lr
  property string title: ""
  property color titleColor: Look.fg
  property string subtitle: ""
  property color subtitleColor: Look.fg
  property string actionGlyph: ""
  property string actionLabel: ""
  property color actionFill: Signals.greenFill
  property real fade: 1
  property alias lead: leadHolder.data
  signal triggered()
  readonly property bool hot: lrMouse.containsMouse && actionGlyph !== ""
  width: parent ? parent.width : 0
  height: Style.space(54)
  radius: Look.radius - Style.space(4)
  color: hot ? Look.hover : Qt.alpha(Look.hover, 0)
  Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }

  Item {
    id: leadHolder
    width: Style.space(36); height: width
    anchors.left: parent.left; anchors.leftMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    opacity: lr.fade
  }
  Column {
    anchors.left: leadHolder.right; anchors.leftMargin: Style.space(12)
    anchors.right: lr.hot ? hint.left : action.visible ? action.left : parent.right; anchors.rightMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space(1)
    Label { width: parent.width; text: lr.title; color: lr.titleColor; font.weight: Font.Medium; opacity: lr.fade }
    Label {
      width: parent.width
      visible: text !== ""
      text: lr.subtitle
      color: lr.subtitleColor
      font.pixelSize: Look.small
      opacity: Qt.colorEqual(lr.subtitleColor, Look.fg) ? 0.6 * lr.fade : 1
    }
  }
  Label {
    id: hint
    anchors.right: action.left; anchors.rightMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    visible: lr.hot
    text: lr.actionLabel
    font.pixelSize: Look.small
    opacity: 0.6
  }
  Rectangle {
    id: action
    visible: lr.actionGlyph !== ""
    anchors.right: parent.right; anchors.rightMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    width: Style.space(32); height: width; radius: width / 2
    color: lr.hot ? lr.actionFill : Look.control
    Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
    Glyph {
      anchors.centerIn: parent
      text: lr.actionGlyph
      font.pixelSize: Look.text
      color: lr.hot ? Look.onColor(lr.actionFill) : Look.fg
    }
  }
  MouseArea {
    id: lrMouse
    anchors.fill: parent
    hoverEnabled: true
    enabled: lr.actionGlyph !== ""
    cursorShape: lr.actionGlyph !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: lr.triggered()
  }
}
