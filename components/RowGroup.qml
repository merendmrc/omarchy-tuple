import QtQuick
import qs.Commons

// Rows that belong together, on one raised surface.
Rectangle {
  default property alias rows: column.data
  readonly property int inset: Style.space(4)
  width: parent ? parent.width : 0
  height: column.implicitHeight + inset * 2
  radius: Look.radius
  color: Look.raised

  Column {
    id: column
    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
    anchors.margins: parent.inset
  }
}
