import QtQuick
import QtQuick.Effects
import qs.Commons
import "../Tuple.js" as Tuple

// A tile in the colors of someone's photo, or in a color of their own when
// they have none. Always dark, for white text on top.
Item {
  id: root
  property string name: ""
  property string source: ""
  property real radius: Look.radius
  property bool hovered: false

  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: root.name === "" ? "#3a3a3c" : Qt.hsla(Tuple.hue(root.name), 0.28, 0.30, 1)
  }
  Image {
    id: photo
    anchors.fill: parent
    source: root.source
    asynchronous: true
    fillMode: Image.PreserveAspectCrop
    sourceSize.width: 96
    sourceSize.height: 96
    visible: false
  }
  Rectangle {
    id: shape
    anchors.fill: parent
    radius: root.radius
    visible: false
    layer.enabled: true
  }
  MultiEffect {
    anchors.fill: parent
    visible: photo.status === Image.Ready
    source: photo
    autoPaddingEnabled: false
    blurEnabled: true
    blur: 1
    blurMax: 64
    saturation: 0.15
    maskEnabled: true
    maskSource: shape
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1.0
  }
  // Dims bright photos enough for the text.
  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: Qt.rgba(0, 0, 0, photo.status === Image.Ready ? (root.hovered ? 0.36 : 0.46) : (root.hovered ? 0 : 0.1))
    Behavior on color { ColorAnimation { duration: Style.duration(150); easing.type: Easing.OutCubic } }
  }
  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: "transparent"
    border.width: 1
    border.color: "#1affffff"
  }
}
