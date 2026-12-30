import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Tuple.js" as Tuple
import "components"

// The card under the bar button: call status and actions, then missed calls,
// people and rooms.
PopupCard {
  id: popup

  // The BarWidget, its TupleClient and its Translations.
  required property var widget
  required property var client
  required property var strings

  anchorItem: widget
  bar: widget.bar
  owner: widget
  open: widget.popupOpen
  contentWidth: popup.fittedContentWidth(Style.space(340))
  contentHeight: popup.fittedContentHeight(column.implicitHeight)

  // Scrolls when a long contact list doesn't fit the screen.
  Flickable {
    anchors.fill: parent
    contentWidth: width
    contentHeight: column.implicitHeight
    interactive: contentHeight > height
    boundsBehavior: Flickable.StopAtBounds
    clip: interactive

    Column {
      id: column
      width: parent.width
      spacing: 0

      Item {
        width: parent.width
        height: Style.space(28)
        Label {
          anchors.left: parent.left; anchors.leftMargin: Style.space(4)
          anchors.verticalCenter: parent.verticalCenter
          text: popup.strings.t("title")
          font.pixelSize: Style.font.heading
          font.bold: true
        }
        Row {
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(10)
          Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            height: Style.space(20)
            width: connRow.implicitWidth + Style.space(16)
            radius: height / 2
            color: Qt.alpha(connDot.color, 0.12)
            Row {
              id: connRow
              anchors.centerIn: parent
              spacing: Style.space(6)
              Rectangle {
                id: connDot
                anchors.verticalCenter: parent.verticalCenter
                width: Style.space(7); height: width; radius: width / 2
                color: popup.client.wantOffline ? Qt.alpha(Signals.fg, 0.35)
                    : popup.client.connected ? Signals.green : popup.client.reachable ? Signals.amber : Signals.red
              }
              Label {
                anchors.verticalCenter: parent.verticalCenter
                text: popup.client.wantOffline ? popup.strings.t("conn.youOff")
                    : popup.client.connected ? popup.strings.t("conn.ok") : popup.client.reachable ? popup.strings.t("conn.reconnecting") : popup.strings.t("conn.off")
                font.pixelSize: Style.font.caption
                opacity: 0.8
              }
            }
          }
          OnlineSwitch {
            anchors.verticalCenter: parent.verticalCenter
            checked: !popup.client.wantOffline
            interactive: popup.client.prefsLoaded && (popup.client.wantOffline || popup.client.canToggleOnline)
            onToggled: popup.client.wantOffline ? popup.widget.goOnline() : popup.widget.goOffline()
          }
        }
      }

      Item { width: 1; height: Style.space(10) }

      Rectangle {
        width: parent.width
        height: card.implicitHeight + Style.space(28)
        radius: Math.max(Style.cornerRadius, Style.space(10))
        color: popup.client.phase === "idle" || popup.client.phase === "offline" ? Qt.alpha(Signals.fg, 0.05) : Qt.alpha(popup.widget.phaseColor, 0.13)
        border.width: popup.widget.ringing ? 1 : 0
        border.color: Qt.alpha(popup.widget.phaseColor, 0.5)
        Behavior on color { ColorAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic } }

        Column {
          id: card
          anchors.left: parent.left; anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.margins: Style.space(14)
          spacing: Style.space(14)

          Row {
            width: parent.width
            spacing: Style.space(12)

            // A person's face when there is someone, the phase icon otherwise.
            Item {
              id: heroLead
              width: Style.space(48); height: width
              anchors.verticalCenter: parent.verticalCenter
              Rectangle {
                id: pulse
                anchors.centerIn: parent
                width: parent.width; height: width; radius: width / 2
                color: "transparent"
                border.width: 2
                border.color: popup.widget.phaseColor
                visible: popup.widget.ringing
                opacity: 0
                SequentialAnimation on scale {
                  running: popup.widget.ringing && popup.widget.popupOpen
                  loops: Animation.Infinite
                  NumberAnimation { from: 1; to: 1.35; duration: Style.duration(1100); easing.type: Easing.OutCubic }
                }
                SequentialAnimation on opacity {
                  running: popup.widget.ringing && popup.widget.popupOpen
                  loops: Animation.Infinite
                  NumberAnimation { from: 0.8; to: 0; duration: Style.duration(1100); easing.type: Easing.OutCubic }
                }
              }
              Avatar {
                anchors.fill: parent
                size: parent.width
                visible: popup.client.peer !== null && popup.client.phase !== "idle" && popup.client.phase !== "offline"
                name: popup.client.peer ? Tuple.personName(popup.client.peer) : ""
                source: popup.client.peer ? (Tuple.avatarUrl(popup.client.peer) || (popup.client.contactFor(popup.client.peer) ? popup.client.contactFor(popup.client.peer).avatar : "")) : ""
              }
              Rectangle {
                anchors.fill: parent
                radius: width / 2
                visible: !(popup.client.peer !== null && popup.client.phase !== "idle" && popup.client.phase !== "offline")
                color: Qt.alpha(popup.widget.phaseColor, 0.16)
                Text {
                  anchors.centerIn: parent
                  textFormat: Text.PlainText
                  text: popup.widget.glyph
                  font.family: Style.font.family
                  font.pixelSize: Style.font.display
                  color: popup.widget.phaseColor
                }
              }
            }

            Column {
              anchors.verticalCenter: parent.verticalCenter
              width: parent.width - heroLead.width - parent.spacing
              spacing: Style.space(3)
              Label {
                width: parent.width
                text: popup.client.phase === "incoming" ? popup.strings.t("card.incomingSub")
                    : popup.client.phase === "outgoing" ? popup.strings.t("card.outgoingSub")
                    : popup.client.phase === "connecting" ? popup.strings.t("card.connectingSub")
                    : popup.client.phase === "call" ? popup.strings.t("card.callSub").arg(popup.client.callStartMs > 0 ? Tuple.duration(popup.client.nowMs - popup.client.callStartMs) : "")
                    : popup.client.phase === "offline" ? (popup.client.wantOffline ? popup.strings.t("conn.youOff") : popup.strings.t("conn.off"))
                    : popup.strings.t("card.idleTag")
                font.pixelSize: Style.font.caption
                font.bold: true
                font.letterSpacing: 0.8
                font.capitalization: Font.AllUppercase
                color: popup.widget.phaseColor
              }
              Label {
                width: parent.width
                font.pixelSize: Style.font.title
                font.bold: true
                text: popup.client.phase === "incoming" ? popup.strings.t("card.incoming").arg(popup.client.peerName)
                    : popup.client.phase === "outgoing" ? popup.strings.t("card.outgoing").arg(popup.client.peerName || popup.strings.t("someone"))
                    : popup.client.phase === "connecting" ? (popup.client.peerName ? popup.strings.t("card.connecting").arg(popup.client.peerName) : popup.strings.t("card.connectingAlone"))
                    : popup.client.phase === "call" ? (popup.client.peerName ? popup.client.peerName : popup.strings.t("card.callAlone"))
                    : popup.client.phase === "offline" ? (popup.client.wantOffline ? popup.strings.t("card.youOff") : popup.strings.t("status.offline"))
                    : popup.strings.t("card.idle")
              }
              Label {
                width: parent.width
                visible: popup.client.phase === "idle" || popup.client.phase === "offline"
                opacity: 0.6
                font.pixelSize: Style.font.bodySmall
                text: popup.client.phase === "offline" ? (popup.client.wantOffline ? popup.strings.t("card.youOffSub") : popup.strings.t("card.offlineSub"))
                    : popup.strings.tn("card.idleSub", popup.client.onlineCount).arg(popup.client.onlineCount)
              }
            }
          }

          Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Style.space(14)
            visible: popup.client.phase !== "idle"
            RoundAction {
              visible: popup.client.phase === "incoming"
              glyph: "\u{F03F5}"; label: popup.strings.t("decline")
              tint: Signals.red; filled: true
              onTriggered: popup.client.decline(popup.client.ringingCallId)
            }
            RoundAction {
              visible: popup.client.phase === "incoming"
              glyph: "\u{F03F2}"; label: popup.strings.t("accept")
              tint: Signals.green; filled: true
              onTriggered: popup.client.accept(popup.client.ringingCallId)
            }
            RoundAction {
              visible: popup.client.phase === "outgoing" || popup.client.phase === "connecting"
              glyph: "\u{F03F5}"; label: popup.strings.t("cancel")
              tint: Signals.red; filled: true
              onTriggered: popup.client.hangUp()
            }
            RoundAction {
              visible: popup.client.phase === "call"
              glyph: popup.client.muted ? "\u{F036D}" : "\u{F036C}"
              label: popup.client.muted ? popup.strings.t("unmute") : popup.strings.t("mute")
              tint: popup.client.muted ? Signals.red : Signals.fg
              onTriggered: popup.client.run(["tuple", "call", popup.client.muted ? "unmute" : "mute"])
            }
            RoundAction {
              visible: popup.client.phase === "call"
              glyph: popup.client.sharing ? "\u{F0D90}" : "\u{F1483}"
              label: popup.client.sharing ? popup.strings.t("unshare") : popup.strings.t("share")
              tint: popup.client.sharing ? Signals.green : Signals.fg
              onTriggered: popup.client.run(["tuple", popup.client.sharing ? "unshare" : "share"])
            }
            RoundAction {
              visible: popup.client.phase === "call"
              glyph: "\u{F03F5}"; label: popup.strings.t("leave")
              tint: Signals.red; filled: true
              onTriggered: popup.client.hangUp()
            }
            RoundAction {
              visible: popup.client.phase === "offline"
              glyph: "\u{F040A}"; label: popup.client.wantOffline ? popup.strings.t("goOnline") : popup.strings.t("startTuple")
              tint: Signals.green
              onTriggered: popup.client.wantOffline ? popup.widget.goOnline() : popup.client.follow()
            }
          }
        }
      }

      // Someone else calling during a call.
      Column {
        id: waitingCall
        readonly property var person: popup.client.waiting ? popup.client.waiting.person : null
        readonly property string personName: person ? Tuple.personName(person) : popup.strings.t("someone")
        width: parent.width
        visible: popup.client.waiting !== null
        topPadding: Style.space(10)
        spacing: Style.space(8)
        Row {
          anchors.horizontalCenter: parent.horizontalCenter
          spacing: Style.space(10)
          Avatar { name: waitingCall.personName; source: Tuple.avatarUrl(waitingCall.person) }
          Label {
            anchors.verticalCenter: parent.verticalCenter
            text: popup.strings.t("card.incoming").arg(waitingCall.personName)
            font.bold: true
          }
        }
        Row {
          anchors.horizontalCenter: parent.horizontalCenter
          spacing: Style.space(14)
          RoundAction {
            glyph: "\u{F03F5}"; label: popup.strings.t("decline")
            tint: Signals.red; filled: true
            onTriggered: popup.client.decline(popup.client.waitingCallId)
          }
          RoundAction {
            glyph: "\u{F03F2}"; label: popup.strings.t("accept")
            tint: Signals.green; filled: true
            onTriggered: popup.client.accept(popup.client.waitingCallId)
          }
        }
      }

      Column {
        width: parent.width
        visible: (popup.client.phase === "call" || popup.client.phase === "outgoing" || popup.client.phase === "connecting") && popup.client.others.length > 1
        SectionTitle { text: popup.strings.t("section.participants") }
        Repeater {
          model: popup.client.others
          ListRow {
            required property var modelData
            title: Tuple.personName(modelData)
            subtitle: !Tuple.isConnected(modelData) ? popup.strings.t("p.ringing")
                    : modelData.muted === true ? popup.strings.t("p.muted") : popup.strings.t("p.talking")
            subtitleColor: !Tuple.isConnected(modelData) ? Signals.amber
                         : modelData.muted === true ? Signals.red : Signals.green
            lead: Avatar {
              name: Tuple.personName(modelData)
              source: Tuple.avatarUrl(modelData) || (popup.client.contactFor(modelData) ? popup.client.contactFor(modelData).avatar : "")
            }
          }
        }
      }

      Column {
        width: parent.width
        visible: popup.client.missed.length > 0 && popup.client.phase !== "offline"
        SectionTitle { text: popup.strings.t("section.missed") }
        Repeater {
          model: popup.client.missed
          ListRow {
            required property var modelData
            title: modelData.name
            subtitle: "\u{F03FA}  " + modelData.when
            subtitleColor: Signals.red
            actionGlyph: modelData.email !== "" && popup.client.phase === "idle" ? "\u{F03F2}" : ""
            actionLabel: popup.strings.t("callBack")
            lead: Avatar { name: modelData.name; source: modelData.avatar }
            onTriggered: popup.client.callPerson(modelData.email)
          }
        }
      }

      Column {
        width: parent.width
        visible: popup.client.reachable
        SectionTitle { text: popup.strings.t("section.online").arg(popup.client.onlineContacts.length) }
        Label {
          visible: popup.client.onlineContacts.length === 0
          text: popup.strings.t("nobody")
          opacity: 0.45
          leftPadding: Style.space(8)
          bottomPadding: Style.space(6)
        }
        Repeater {
          model: popup.client.onlineContacts
          ListRow {
            required property var modelData
            readonly property bool canCall: modelData.status === "online" && popup.client.phase === "idle"
            readonly property bool canJoin: modelData.status === "busy" && popup.client.phase !== "incoming"
            title: modelData.name
            subtitle: modelData.status === "busy" ? popup.strings.t("st.busy")
                    : modelData.idle ? popup.strings.t("st.away") : popup.strings.t("st.online")
            subtitleColor: modelData.status === "busy" ? Signals.amber : Signals.fg
            actionGlyph: canCall ? "\u{F03F2}" : canJoin ? "\u{F0849}" : ""
            actionLabel: canCall ? popup.strings.t("call") : popup.strings.t("join")
            actionTint: canCall ? Signals.green : Signals.amber
            lead: Avatar {
              name: modelData.name
              source: modelData.avatar
              status: modelData.status
              opacity: modelData.idle ? 0.6 : 1
            }
            onTriggered: {
              if (canCall) popup.client.callPerson(modelData.email)
              else if (canJoin) popup.client.joinPerson(modelData.email)
            }
          }
        }
      }

      Column {
        width: parent.width
        visible: popup.client.reachable && popup.client.offlineContacts.length > 0
        SectionTitle { text: popup.strings.t("section.offline").arg(popup.client.offlineContacts.length) }
        Repeater {
          model: popup.client.offlineContacts
          ListRow {
            required property var modelData
            height: Style.space(38)
            title: modelData.name
            fade: 0.55
            lead: Avatar { name: modelData.name; source: modelData.avatar; status: "offline"; size: Style.space(26) }
          }
        }
      }

      Column {
        width: parent.width
        visible: popup.client.reachable && popup.client.rooms.length > 0
        SectionTitle { text: popup.strings.t("section.rooms") }
        Repeater {
          model: popup.client.rooms
          ListRow {
            required property var modelData
            title: modelData.name
            subtitle: modelData.people.length > 0
                ? modelData.people.slice(0, 3).join(", ") + (modelData.people.length > 3 ? " +" + (modelData.people.length - 3) : "")
                : popup.strings.t("room.empty")
            subtitleColor: modelData.people.length > 0 ? Signals.green : Signals.fg
            actionGlyph: "\u{F0342}"
            actionLabel: modelData.personal ? popup.strings.t("room.joinCopy") : popup.strings.t("join")
            actionTint: Commons.Color.accent
            lead: Rectangle {
              width: Style.space(30); height: width
              radius: Math.max(Style.cornerRadius, Style.space(8))
              color: modelData.people.length > 0 ? Qt.alpha(Signals.green, 0.16) : Qt.alpha(Signals.fg, 0.08)
              Text {
                anchors.centerIn: parent
                textFormat: Text.PlainText
                text: modelData.personal ? "\u{F0004}" : "\u{F0849}"
                font.family: Style.font.family
                font.pixelSize: Style.font.icon
                color: modelData.people.length > 0 ? Signals.green : Qt.alpha(Signals.fg, 0.7)
              }
            }
            onTriggered: {
              if (modelData.personal) Quickshell.execDetached(["wl-copy", modelData.url])
              popup.client.run(["tuple", "call", "join", "--switch", modelData.url])
              popup.widget.close()
            }
          }
        }
      }
    }
  }
}
