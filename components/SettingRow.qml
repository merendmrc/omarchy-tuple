import QtQuick
import qs.Commons

// A setting: what it is on the left, its control on the right.
Item {
  id: root
  property string title: ""
  property string note: ""
  default property alias control: holder.data
  width: parent ? parent.width : 0
  height: Math.max(Style.space(46), texts.implicitHeight + Style.space(16))

  Column {
    id: texts
    anchors.left: parent.left; anchors.leftMargin: Style.space(10)
    anchors.right: holder.left; anchors.rightMargin: Style.space(10)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space(1)
    Label { width: parent.width; text: root.title }
    Label {
      width: parent.width
      visible: text !== ""
      text: root.note
      font.pixelSize: Look.small
      wrapMode: Text.WordWrap
      opacity: 0.6
    }
  }
  Item {
    id: holder
    anchors.right: parent.right; anchors.rightMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    width: childrenRect.width; height: childrenRect.height
  }
}
