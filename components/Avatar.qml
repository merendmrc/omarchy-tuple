import QtQuick
import QtQuick.Effects
import qs.Commons
import "../Tuple.js" as Tuple

// A round photo, or initials when there is none, with a presence badge.
Item {
  id: av
  property string name: ""
  property string source: ""
  property string status: ""
  property real size: Style.space(36)
  // What the badge sits on, for the ring that separates the two.
  property color ground: Look.raised
  width: size; height: size

  Rectangle {
    anchors.fill: parent
    radius: width / 2
    // Each person keeps a color of their own.
    color: Qt.hsla(Tuple.hue(av.name), 0.45, 0.55, 1)
    visible: photo.status !== Image.Ready
    Label {
      anchors.centerIn: parent
      text: Tuple.initials(av.name)
      font.pixelSize: Math.round(av.size * 0.38)
      font.weight: Font.DemiBold
      color: "white"
    }
  }
  Image {
    id: photo
    anchors.fill: parent
    source: av.source
    visible: status === Image.Ready
    asynchronous: true
    fillMode: Image.PreserveAspectCrop
    sourceSize.width: av.size * 2
    sourceSize.height: av.size * 2
    layer.enabled: visible
    layer.effect: MultiEffect { maskEnabled: true; maskSource: photoMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1.0 }
  }
  Rectangle {
    id: photoMask
    anchors.fill: parent
    radius: width / 2
    visible: false
    layer.enabled: true
  }
  Rectangle {
    visible: av.status !== ""
    width: Math.round(av.size * 0.36); height: width; radius: width / 2
    anchors.right: parent.right; anchors.bottom: parent.bottom
    anchors.rightMargin: -Style.space(2); anchors.bottomMargin: -Style.space(2)
    color: Signals.statusColor(av.status)
    border.width: Math.max(2, Style.space(2))
    border.color: av.ground
  }
}
