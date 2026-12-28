import QtQuick
import qs.Commons

Item {
  id: tg
  property bool checked: false
  property bool interactive: true
  signal toggled()
  implicitWidth: Style.space(34)
  implicitHeight: Style.space(20)
  opacity: interactive ? 1 : 0.4
  Rectangle {
    anchors.fill: parent
    radius: height / 2
    color: tg.checked ? Signals.green : (tgMouse.containsMouse ? Qt.alpha(Signals.fg, 0.26) : Qt.alpha(Signals.fg, 0.18))
    Behavior on color { ColorAnimation { duration: Style.duration(150); easing.type: Easing.OutCubic } }
  }
  Rectangle {
    width: parent.height - Style.space(6); height: width; radius: width / 2
    y: Style.space(3)
    // Knob on the trailing side when on, mirrored for right-to-left.
    x: (tg.checked !== tg.LayoutMirroring.enabled) ? parent.width - width - Style.space(3) : Style.space(3)
    color: "white"
    Behavior on x {
      NumberAnimation { duration: Style.duration(150); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
    }
  }
  MouseArea {
    id: tgMouse
    anchors.fill: parent
    enabled: tg.interactive
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: tg.toggled()
  }
}
