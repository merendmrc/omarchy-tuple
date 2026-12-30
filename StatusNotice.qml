import QtQuick
import qs.Commons
import qs.Commons as Commons
import "components"

// What the card says when there is no Tuple to show, and the button that
// mends it: install it, sign in, go online or start it.
Column {
  id: root
  required property var card
  readonly property string trouble: card.client.trouble
  readonly property var signIn: card.widget.signIn
  readonly property bool pasting: trouble === "signedOut" && (signIn.step === "code" || signIn.step === "checking")
  readonly property bool working: trouble === "signedOut" && (signIn.step === "opening" || signIn.step === "checking")
  function t(key) { return card.strings.t(key) }

  topPadding: Style.space(12)
  bottomPadding: Style.space(16)
  spacing: Style.space(14)

  Rectangle {
    anchors.horizontalCenter: parent.horizontalCenter
    width: Style.space(72); height: width; radius: width / 2
    color: Look.raised
    Glyph {
      anchors.centerIn: parent
      text: root.trouble === "missing" ? "\u{F01DA}" : root.trouble === "signedOut" ? "\u{F0004}" : root.card.widget.glyph
      font.pixelSize: Style.fontPx(2.5)
      opacity: 0.7
    }
  }
  Column {
    width: parent.width
    spacing: Style.space(3)
    Label {
      width: parent.width
      horizontalAlignment: Text.AlignHCenter
      font.pixelSize: Look.heading
      font.weight: Font.DemiBold
      text: root.trouble === "missing" ? (root.card.client.installing ? root.t("setup.installing") : root.t("setup.missing"))
          : root.trouble === "signedOut" ? (root.pasting ? root.t("signIn.codeTitle") : root.t("signIn.title"))
          : root.trouble === "youOff" ? root.t("card.youOff")
          : root.trouble === "down" ? root.t("status.offline") : root.t("card.connectingSub")
    }
    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      width: parent.width - Style.space(40)
      visible: text !== ""
      horizontalAlignment: Text.AlignHCenter
      wrapMode: Text.WordWrap
      opacity: 0.6
      text: root.trouble === "missing" ? (root.card.client.installing ? root.t("setup.installingSub") : root.t("setup.missingSub"))
          : root.trouble === "signedOut" ? (root.pasting ? root.t("signIn.codeSub") : root.t("signIn.sub"))
          : root.trouble === "youOff" ? root.t("card.youOffSub")
          : root.trouble === "down" ? root.t("card.offlineSub") : ""
    }
    Label {
      anchors.horizontalCenter: parent.horizontalCenter
      width: parent.width - Style.space(40)
      visible: root.trouble === "signedOut" && root.signIn.problem !== ""
      topPadding: Style.space(6)
      horizontalAlignment: Text.AlignHCenter
      wrapMode: Text.WordWrap
      color: Signals.red
      text: visible ? root.t("signIn.problem." + root.signIn.problem) : ""
    }
  }
  PillAction {
    anchors.horizontalCenter: parent.horizontalCenter
    visible: root.trouble !== ""
    usable: !root.working
    readonly property bool reopening: root.trouble === "missing" && root.card.client.installing
    fill: reopening ? Look.control : Commons.Color.accent
    label: reopening ? root.t("setup.again") : root.trouble === "missing" ? root.t("setup.install")
         : root.trouble === "signedOut" ? (root.signIn.step === "opening" ? root.t("signIn.opening") : root.signIn.step === "checking" ? root.t("signIn.checking")
             : root.pasting ? root.t("signIn.paste") : root.t("signIn.start"))
         : root.trouble === "youOff" ? root.t("goOnline") : root.t("startTuple")
    onTriggered: {
      if (root.trouble === "missing") root.card.widget.install()
      else if (root.trouble === "signedOut") root.pasting ? root.signIn.paste() : root.signIn.start()
      else if (root.trouble === "youOff") root.card.widget.goOnline()
      else root.card.client.follow()
    }
  }
  // A way back to the browser step, for a page that was closed.
  Label {
    anchors.horizontalCenter: parent.horizontalCenter
    visible: root.pasting && !root.working
    text: root.t("signIn.again")
    font.pixelSize: Look.small
    opacity: again.containsMouse ? 1 : 0.6
    MouseArea {
      id: again
      anchors.fill: parent
      anchors.margins: -Style.space(6)
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: root.signIn.start()
    }
  }
}
