import QtQuick
import qs.Commons
import qs.Commons as Commons
import "components"

// A newer Tuple is out: update to it, or not be asked about this one again.
Rectangle {
  id: root
  required property var card
  readonly property string version: card.widget.updates.available
  height: Style.space(58)
  radius: Look.radius
  color: Look.raised

  Rectangle {
    id: icon
    anchors.left: parent.left; anchors.leftMargin: Style.space(10)
    anchors.verticalCenter: parent.verticalCenter
    width: Style.space(36); height: width; radius: width / 2
    color: Commons.Color.accent
    Glyph { anchors.centerIn: parent; text: "\u{F01DA}"; color: Look.onColor(Commons.Color.accent) }
  }
  Column {
    anchors.left: icon.right; anchors.leftMargin: Style.space(12)
    anchors.right: button.left; anchors.rightMargin: Style.space(8)
    anchors.verticalCenter: parent.verticalCenter
    Label { width: parent.width; text: root.card.strings.t("update.title"); font.weight: Font.DemiBold }
    Label { width: parent.width; text: root.card.versionDay(root.version); font.pixelSize: Look.small; opacity: 0.6 }
  }
  PillAction {
    id: button
    anchors.right: close.left; anchors.rightMargin: Style.space(6)
    anchors.verticalCenter: parent.verticalCenter
    height: Style.space(32)
    textSize: Look.small
    label: root.card.strings.t("update.now")
    onTriggered: root.card.widget.install()
  }
  Item {
    id: close
    anchors.right: parent.right; anchors.rightMargin: Style.space(6)
    anchors.verticalCenter: parent.verticalCenter
    width: Style.space(26); height: width
    Glyph { anchors.centerIn: parent; text: "\u{F0156}"; font.pixelSize: Look.text; opacity: dismiss.containsMouse ? 1 : 0.5 }
    MouseArea {
      id: dismiss
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.card.widget.prefs.set("skippedVersion", root.version)
    }
  }
}
