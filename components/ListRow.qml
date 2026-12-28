import QtQuick
import qs.Commons
import qs.Commons as Commons

// A person or room row: leading item, two lines of text, and an action that
// shows on hover.
Rectangle {
  id: lr
  property string title: ""
  property string subtitle: ""
  property color subtitleColor: Signals.fg
  property string actionGlyph: ""
  property string actionLabel: ""
  property color actionTint: Signals.green
  property real fade: 1
  property alias lead: leadHolder.data
  signal triggered()
  readonly property bool hot: lrMouse.containsMouse && actionGlyph !== ""
  width: parent ? parent.width : 0
  height: Style.space(44)
  radius: Math.max(Style.cornerRadius, Style.space(6))
  color: hot ? Style.hoverFill : "transparent"
  Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }

  Item {
    id: leadHolder
    width: Style.space(30); height: Style.space(30)
    anchors.left: parent.left; anchors.leftMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    opacity: lr.fade
  }
  Column {
    anchors.left: leadHolder.right; anchors.leftMargin: Style.space(10)
    anchors.right: action.left; anchors.rightMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space(1)
    Label { width: parent.width; text: lr.title; opacity: lr.fade }
    Label {
      width: parent.width
      visible: text !== ""
      text: lr.subtitle
      color: lr.subtitleColor
      font.pixelSize: Style.font.bodySmall
      opacity: lr.subtitleColor === Signals.fg ? 0.5 * lr.fade : 0.9
    }
  }
  Rectangle {
    id: action
    visible: lr.actionGlyph !== ""
    anchors.right: parent.right; anchors.rightMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    height: Style.space(26)
    width: lr.hot ? actionRow.implicitWidth + Style.space(18) : height
    radius: height / 2
    color: lr.hot ? lr.actionTint : Qt.alpha(lr.actionTint, 0.14)
    Behavior on width { NumberAnimation { duration: Style.duration(160); easing.type: Easing.OutCubic } }
    Row {
      id: actionRow
      anchors.centerIn: parent
      spacing: Style.space(5)
      Text {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: lr.actionGlyph
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        color: lr.hot ? Commons.Color.popups.background : lr.actionTint
      }
      Label {
        anchors.verticalCenter: parent.verticalCenter
        visible: lr.hot
        text: lr.actionLabel
        font.pixelSize: Style.font.bodySmall
        font.bold: true
        color: Commons.Color.popups.background
      }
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
