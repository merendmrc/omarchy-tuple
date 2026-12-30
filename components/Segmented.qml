import QtQuick
import qs.Commons

// A choice between a few named values, all in view.
Rectangle {
  id: root
  // [{ value, label }]
  property var options: []
  property string value: ""
  signal chosen(string value)
  implicitWidth: row.implicitWidth + Style.space(4)
  implicitHeight: Style.space(30)
  width: implicitWidth; height: implicitHeight
  radius: height / 2
  color: Look.control

  Row {
    id: row
    anchors.centerIn: parent
    Repeater {
      model: root.options
      Rectangle {
        id: option
        required property var modelData
        readonly property bool on: modelData.value === root.value
        width: caption.implicitWidth + Style.space(20)
        height: root.height - Style.space(4)
        radius: height / 2
        color: on ? Look.fg : Qt.alpha(Look.fg, mouse.containsMouse ? 0.1 : 0)
        Behavior on color { ColorAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
        Label {
          id: caption
          anchors.centerIn: parent
          text: option.modelData.label
          font.pixelSize: Look.small
          font.weight: option.on ? Font.DemiBold : Font.Normal
          color: option.on ? Look.surface : Look.fg
        }
        MouseArea {
          id: mouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: if (!option.on) root.chosen(option.modelData.value)
        }
      }
    }
  }
}
