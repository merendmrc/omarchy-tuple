import QtQuick
import Quickshell
import qs.Commons
import "components"

// Who is signed in, their links to hand out, and signing out.
Column {
  id: root
  required property var card
  readonly property var me: card.client.me || ({ name: "", email: "", avatar: "", team: "", guestInvite: "", teamInvite: "" })
  readonly property var room: card.client.rooms.find(r => r.personal) || null
  function t(key) { return card.strings.t(key) }
  function copy(text) { Quickshell.execDetached(["wl-copy", "--", text]) }

  Item {
    width: parent.width
    height: person.implicitHeight + Style.space(40)
    Poster { anchors.fill: parent; name: root.me.name; source: root.me.avatar }
    Column {
      id: person
      anchors.left: parent.left; anchors.right: parent.right
      anchors.margins: Style.space(14)
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(2)
      Avatar {
        anchors.horizontalCenter: parent.horizontalCenter
        size: Style.space(76)
        name: root.me.name
        source: root.me.avatar
      }
      Item { width: 1; height: Style.space(8) }
      Label {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.me.name
        color: "white"
        font.pixelSize: Look.title
        font.weight: Font.DemiBold
      }
      Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: root.me.email; color: "white"; opacity: 0.8 }
      Label {
        width: parent.width
        visible: text !== ""
        horizontalAlignment: Text.AlignHCenter
        text: root.me.team
        color: "white"
        font.pixelSize: Look.small
        opacity: 0.8
      }
    }
  }

  SectionTitle { visible: links.visible; text: root.t("profile.links") }
  RowGroup {
    id: links
    visible: root.room !== null || root.me.guestInvite !== "" || root.me.teamInvite !== ""
    ActionRow {
      visible: root.room !== null
      glyph: "\u{F0339}"; title: root.t("profile.room"); doneText: root.t("copied")
      onTriggered: root.copy(root.room.url)
    }
    ActionRow {
      visible: root.me.guestInvite !== ""
      glyph: "\u{F0014}"; title: root.t("profile.guest"); doneText: root.t("copied")
      onTriggered: root.copy(root.me.guestInvite)
    }
    ActionRow {
      visible: root.me.teamInvite !== ""
      glyph: "\u{F0849}"; title: root.t("profile.team"); doneText: root.t("copied")
      onTriggered: root.copy(root.me.teamInvite)
    }
  }

  SectionTitle { text: root.t("profile.account") }
  RowGroup {
    ActionRow {
      glyph: "\u{F03CC}"; title: root.t("profile.web")
      onTriggered: {
        Quickshell.execDetached(["xdg-open", "https://production.tuple.app/profile"])
        root.card.widget.close()
      }
    }
    ActionRow {
      glyph: "\u{F0343}"; title: root.t("profile.signOut"); confirmText: root.t("profile.signOutSure")
      tint: Signals.red
      usable: root.card.idle
      onTriggered: root.card.widget.signOut()
    }
  }
}
