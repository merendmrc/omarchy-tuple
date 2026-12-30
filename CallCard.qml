import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Tuple.js" as Tuple
import "components"

// The card under the bar button: the call and its buttons, or the people to
// call when there is none, then missed calls and rooms. The profile and the
// settings are pages of it.
PopupCard {
  id: popup

  // The BarWidget, its TupleClient and its Translations.
  required property var widget
  required property var client
  required property var strings

  readonly property string phase: client.phase
  readonly property bool idle: phase === "idle"
  // main | profile | settings. A call or signing out brings back the main page.
  property string page: "main"
  readonly property string shownPage: inCall || (page === "profile" && !hasProfile) ? "main" : page
  readonly property bool hasProfile: client.me !== null
  onInCallChanged: if (inCall) page = "main"
  onHasProfileChanged: if (!hasProfile && page === "profile") page = "main"
  readonly property bool ringingOut: phase === "outgoing" || phase === "connecting"
  readonly property bool inCall: phase === "call" || ringingOut || phase === "incoming"
  // People are what the card is opened for, so a handful get a tile each. A
  // longer list, or one below a call, is rows.
  readonly property bool tiles: idle && client.onlineContacts.length <= 6

  // Calls carry no photo of their own for some people; their contact does.
  function avatarOf(person) {
    const contact = client.contactFor(person)
    return Tuple.avatarUrl(person) || (contact ? contact.avatar : "")
  }
  // Tuple's versions are dates, which say more than their number does.
  function versionDay(version) {
    const day = Tuple.versionDate(version)
    return day ? Qt.locale(Commons.I18n.formatLocale).toString(day, "d MMMM yyyy") : version
  }
  function versionName(version) { return strings.t("version").arg(versionDay(version)) }
  function statusOf(contact) {
    return contact.status === "busy" ? strings.t("st.busy") : contact.idle ? strings.t("st.away") : strings.t("st.online")
  }
  function canCall(contact) { return contact.status === "online" && idle }
  function canJoin(contact) { return contact.status === "busy" && phase !== "incoming" }
  function reach(contact) {
    if (canCall(contact)) client.callPerson(contact.email)
    else if (canJoin(contact)) client.joinPerson(contact.email)
  }

  anchorItem: widget
  bar: widget.bar
  owner: widget
  open: widget.popupOpen
  onOpenChanged: if (open) page = "main"

  // Floats clear of the bar even when windows have no gaps. The shadow's room
  // is part of the popup, so it comes off the margin.
  readonly property int float: Math.max(Style.gapsOut, Style.space(8))
  margin: popup.float - frame.room
  padding: Look.padding
  contentWidth: popup.fittedContentWidth(Style.space(352) + frame.room * 2)
  contentHeight: popup.fittedContentHeight(column.implicitHeight, popup.availableCardHeight - frame.room * 2) + frame.room * 2

  CardFrame { id: frame; room: Style.space(24) }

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

      // ---- Title, profile, settings and the online switch ------------------------
      Item {
        width: parent.width
        height: Style.space(44)
        IconButton {
          id: back
          anchors.left: parent.left; anchors.leftMargin: Style.space(4)
          anchors.verticalCenter: parent.verticalCenter
          visible: popup.shownPage !== "main"
          glyph: Commons.I18n.rightToLeft ? "\u{F0142}" : "\u{F0141}"
          onTriggered: popup.page = "main"
        }
        Avatar {
          id: self
          anchors.left: parent.left; anchors.leftMargin: Style.space(4)
          anchors.verticalCenter: parent.verticalCenter
          visible: popup.shownPage === "main" && popup.client.me !== null
          size: Style.space(36)
          name: popup.client.me ? popup.client.me.name : ""
          source: popup.client.me ? popup.client.me.avatar : ""
          opacity: profileMouse.containsMouse && profileMouse.enabled ? 0.8 : 1
          MouseArea {
            id: profileMouse
            anchors.fill: parent
            enabled: !popup.inCall
            hoverEnabled: true
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: popup.page = "profile"
          }
        }
        Column {
          anchors.left: back.visible ? back.right : self.visible ? self.right : parent.left
          anchors.leftMargin: Style.space(back.visible || self.visible ? 10 : 8)
          anchors.verticalCenter: parent.verticalCenter
          Label {
            text: popup.shownPage === "profile" ? popup.strings.t("profile.title") : popup.shownPage === "settings" ? popup.strings.t("set.title") : popup.strings.t("title")
            font.pixelSize: Look.heading
            font.weight: Font.DemiBold
          }
          Label {
            readonly property string trouble: popup.client.trouble
            readonly property bool fine: trouble !== "down" && (trouble !== "" || !popup.client.reachable || popup.client.connected)
            visible: popup.shownPage === "main" && text !== ""
            text: trouble === "missing" ? popup.strings.t("conn.missing") : trouble === "signedOut" ? popup.strings.t("conn.signedOut")
                : trouble === "youOff" ? popup.strings.t("conn.youOff") : trouble === "down" ? popup.strings.t("conn.off")
                : popup.client.connected ? popup.strings.t("conn.ok") : popup.client.reachable ? popup.strings.t("conn.reconnecting") : ""
            font.pixelSize: Look.small
            color: fine ? Look.fg : popup.client.reachable ? Signals.amber : Signals.red
            opacity: fine ? 0.6 : 1
          }
        }
        Row {
          anchors.right: parent.right; anchors.rightMargin: Style.space(6)
          anchors.verticalCenter: parent.verticalCenter
          visible: popup.shownPage === "main"
          spacing: Style.space(12)
          IconButton {
            anchors.verticalCenter: parent.verticalCenter
            visible: !popup.inCall
            glyph: "\u{F0493}"
            onTriggered: popup.page = "settings"
          }
          Switch {
            anchors.verticalCenter: parent.verticalCenter
            visible: popup.client.trouble !== "missing" && popup.client.trouble !== "signedOut"
            checked: !popup.client.wantOffline
            interactive: popup.client.prefsLoaded && (popup.client.wantOffline || popup.client.canToggleOnline)
            onToggled: popup.client.wantOffline ? popup.widget.goOnline() : popup.widget.goOffline()
          }
        }
      }
      Item { width: 1; height: Style.space(10) }

      Loader {
        width: parent.width
        active: popup.shownPage === "profile"
        visible: active
        sourceComponent: ProfilePage { card: popup }
      }
      Loader {
        width: parent.width
        active: popup.shownPage === "settings"
        visible: active
        sourceComponent: SettingsPage { card: popup }
      }

      // ---- The call -------------------------------------------------------------
      Item {
        id: hero
        readonly property var peer: popup.client.peer
        width: parent.width
        height: heroColumn.implicitHeight + Style.space(24) + Style.space(18)
        visible: popup.inCall

        Poster {
          anchors.fill: parent
          name: hero.peer ? Tuple.personName(hero.peer) : ""
          source: popup.avatarOf(hero.peer)
        }
        Column {
          id: heroColumn
          anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
          anchors.leftMargin: Style.space(14); anchors.rightMargin: Style.space(14)
          anchors.topMargin: Style.space(24)
          spacing: Style.space(14)

          Item {
            width: Style.space(88); height: width
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle {
              anchors.centerIn: parent
              width: parent.width; height: width; radius: width / 2
              color: "transparent"
              border.width: 2
              border.color: "white"
              visible: popup.widget.ringing
              opacity: 0
              SequentialAnimation on scale {
                running: popup.widget.ringing && popup.widget.popupOpen
                loops: Animation.Infinite
                NumberAnimation { from: 1; to: 1.25; duration: Style.duration(1300); easing.type: Easing.OutCubic }
              }
              SequentialAnimation on opacity {
                running: popup.widget.ringing && popup.widget.popupOpen
                loops: Animation.Infinite
                NumberAnimation { from: 0.6; to: 0; duration: Style.duration(1300); easing.type: Easing.OutCubic }
              }
            }
            Avatar {
              visible: hero.peer !== null
              size: parent.width
              name: hero.peer ? Tuple.personName(hero.peer) : ""
              source: popup.avatarOf(hero.peer)
            }
            Rectangle {
              anchors.fill: parent
              radius: width / 2
              visible: hero.peer === null
              color: "#33ffffff"
              Glyph { anchors.centerIn: parent; text: popup.widget.glyph; color: "white"; font.pixelSize: Style.fontPx(3) }
            }
          }

          Column {
            width: parent.width
            spacing: Style.space(2)
            Label {
              width: parent.width
              horizontalAlignment: Text.AlignHCenter
              color: "white"
              font.pixelSize: Look.title
              font.weight: Font.DemiBold
              text: popup.client.peerName !== "" ? popup.client.peerName
                  : popup.phase === "connecting" ? popup.strings.t("card.connectingAlone")
                  : popup.phase === "call" ? popup.strings.t("card.callAlone")
                  : popup.strings.t("someone")
            }
            Label {
              width: parent.width
              horizontalAlignment: Text.AlignHCenter
              color: "white"
              opacity: 0.8
              font.features: { "tnum": 1 }
              text: popup.phase === "incoming" ? popup.strings.t("card.incomingSub")
                  : popup.phase === "outgoing" ? popup.strings.t("card.outgoingSub")
                  : popup.phase === "connecting" ? popup.strings.t("card.connectingSub")
                  : popup.strings.t("card.callSub").arg(popup.client.callStartMs > 0 ? Tuple.duration(popup.client.nowMs - popup.client.callStartMs) : "")
            }
          }

          Row {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: Style.space(4)
            spacing: popup.phase === "incoming" ? Style.space(36) : 0
            RoundAction {
              visible: popup.phase === "incoming"
              size: Style.space(60)
              glyph: "\u{F03F5}"; label: popup.strings.t("decline")
              fill: Signals.redFill
              onTriggered: popup.client.decline(popup.client.ringingCallId)
            }
            RoundAction {
              visible: popup.phase === "incoming"
              size: Style.space(60)
              glyph: "\u{F03F2}"; label: popup.strings.t("accept")
              fill: Signals.greenFill
              onTriggered: popup.client.accept(popup.client.ringingCallId)
            }
            RoundAction {
              visible: popup.phase === "call"
              glyph: popup.client.muted ? "\u{F036D}" : "\u{F036C}"
              label: popup.client.muted ? popup.strings.t("unmute") : popup.strings.t("mute")
              lit: popup.client.muted
              onTriggered: popup.client.run(["tuple", "call", popup.client.muted ? "unmute" : "mute"])
            }
            RoundAction {
              visible: popup.phase === "call"
              glyph: popup.client.sharing ? "\u{F0D90}" : "\u{F1483}"
              label: popup.client.sharing ? popup.strings.t("unshare") : popup.strings.t("share")
              lit: popup.client.sharing
              onTriggered: popup.client.run(["tuple", popup.client.sharing ? "unshare" : "share"])
            }
            RoundAction {
              visible: popup.phase === "call" || popup.ringingOut
              glyph: "\u{F03F5}"; label: popup.ringingOut ? popup.strings.t("cancel") : popup.strings.t("leave")
              fill: Signals.redFill
              onTriggered: popup.client.hangUp()
            }
          }
        }
      }

      // ---- Someone else calling during a call -----------------------------------
      Item { width: 1; height: Look.gap; visible: waitingCall.visible }
      Item {
        id: waitingCall
        readonly property var person: popup.client.waiting ? popup.client.waiting.person : null
        readonly property string personName: person ? Tuple.personName(person) : popup.strings.t("someone")
        width: parent.width
        height: Style.space(66)
        visible: popup.client.waiting !== null
        Poster { anchors.fill: parent; name: waitingCall.personName; source: popup.avatarOf(waitingCall.person) }
        Avatar {
          id: waitingFace
          anchors.left: parent.left; anchors.leftMargin: Style.space(12)
          anchors.verticalCenter: parent.verticalCenter
          size: Style.space(42)
          name: waitingCall.personName
          source: popup.avatarOf(waitingCall.person)
        }
        Column {
          anchors.left: waitingFace.right; anchors.leftMargin: Style.space(12)
          anchors.right: waitingButtons.left; anchors.rightMargin: Style.space(8)
          anchors.verticalCenter: parent.verticalCenter
          Label { width: parent.width; text: waitingCall.personName; color: "white"; font.weight: Font.DemiBold }
          Label { width: parent.width; text: popup.strings.t("card.incomingSub"); color: "white"; opacity: 0.8; font.pixelSize: Look.small }
        }
        Row {
          id: waitingButtons
          anchors.right: parent.right; anchors.rightMargin: Style.space(12)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(12)
          RoundAction {
            size: Style.space(42)
            glyph: "\u{F03F5}"; fill: Signals.redFill
            onTriggered: popup.client.decline(popup.client.waitingCallId)
          }
          RoundAction {
            size: Style.space(42)
            glyph: "\u{F03F2}"; fill: Signals.greenFill
            onTriggered: popup.client.accept(popup.client.waitingCallId)
          }
        }
      }

      // ---- Why there is nobody to call --------------------------------------------
      Loader {
        width: parent.width
        active: popup.shownPage === "main" && popup.phase === "offline"
        visible: active
        sourceComponent: StatusNotice { card: popup }
      }

      // ---- A newer Tuple ------------------------------------------------------------
      UpdateBanner {
        id: banner
        card: popup
        width: parent.width
        visible: popup.shownPage === "main" && popup.idle && version !== "" && version !== popup.widget.prefs.skippedVersion
      }
      Item { width: 1; height: Look.gap; visible: banner.visible }

      // ---- People -------------------------------------------------------------------
      Column {
        width: parent.width
        visible: (popup.phase === "call" || popup.ringingOut) && popup.client.others.length > 1
        SectionTitle { text: popup.strings.t("section.participants") }
        RowGroup {
          Repeater {
            model: popup.client.others
            ListRow {
              required property var modelData
              title: Tuple.personName(modelData)
              subtitle: !Tuple.isConnected(modelData) ? popup.strings.t("p.ringing")
                      : modelData.muted === true ? popup.strings.t("p.muted") : popup.strings.t("p.talking")
              subtitleColor: !Tuple.isConnected(modelData) ? Signals.amber
                           : modelData.muted === true ? Signals.red : Look.fg
              lead: Avatar { name: Tuple.personName(modelData); source: popup.avatarOf(modelData) }
            }
          }
        }
      }

      Grid {
        id: people
        readonly property bool alone: popup.client.onlineContacts.length === 1
        visible: popup.shownPage === "main" && popup.tiles && popup.client.onlineContacts.length > 0
        columns: alone ? 1 : 2
        spacing: Look.gap
        Repeater {
          model: popup.tiles ? popup.client.onlineContacts : []
          PersonTile {
            required property var modelData
            width: people.alone ? column.width : Math.floor((column.width - people.spacing) / 2)
            name: modelData.name
            source: modelData.avatar
            status: modelData.status
            statusText: popup.statusOf(modelData)
            away: modelData.idle && modelData.status === "online"
            actionGlyph: popup.canCall(modelData) ? "\u{F03F2}" : popup.canJoin(modelData) ? "\u{F0849}" : ""
            actionLabel: popup.canCall(modelData) ? popup.strings.t("call") : popup.strings.t("join")
            actionFill: popup.canCall(modelData) ? Signals.greenFill : Signals.amber
            onTriggered: popup.reach(modelData)
          }
        }
      }
      Label {
        visible: popup.shownPage === "main" && popup.idle && popup.client.onlineContacts.length === 0
        width: parent.width
        text: popup.strings.t("nobody")
        horizontalAlignment: Text.AlignHCenter
        opacity: 0.6
        topPadding: Style.space(24)
        bottomPadding: Style.space(24)
      }

      Column {
        width: parent.width
        visible: popup.shownPage === "main" && popup.client.missed.length > 0 && popup.phase !== "offline"
        SectionTitle { text: popup.strings.t("section.missed") }
        RowGroup {
          Repeater {
            model: popup.client.missed
            ListRow {
              required property var modelData
              title: modelData.name
              titleColor: Signals.red
              subtitle: modelData.when
              actionGlyph: modelData.email !== "" && popup.idle ? "\u{F03F2}" : ""
              actionLabel: popup.strings.t("callBack")
              lead: Avatar { name: modelData.name; source: modelData.avatar }
              onTriggered: popup.client.callPerson(modelData.email)
            }
          }
        }
      }

      Column {
        width: parent.width
        visible: popup.shownPage === "main" && popup.client.reachable && !popup.tiles && popup.client.onlineContacts.length > 0
        SectionTitle { text: popup.strings.t("section.online").arg(popup.client.onlineContacts.length) }
        RowGroup {
          Repeater {
            model: popup.tiles ? [] : popup.client.onlineContacts
            ListRow {
              required property var modelData
              title: modelData.name
              subtitle: popup.statusOf(modelData)
              subtitleColor: modelData.status === "busy" ? Signals.amber : Look.fg
              actionGlyph: popup.canCall(modelData) ? "\u{F03F2}" : popup.canJoin(modelData) ? "\u{F0849}" : ""
              actionLabel: popup.canCall(modelData) ? popup.strings.t("call") : popup.strings.t("join")
              actionFill: popup.canCall(modelData) ? Signals.greenFill : Signals.amber
              lead: Avatar {
                name: modelData.name
                source: modelData.avatar
                status: modelData.status
                opacity: modelData.idle ? 0.6 : 1
              }
              onTriggered: popup.reach(modelData)
            }
          }
        }
      }

      // ---- Rooms ----------------------------------------------------------------------
      Column {
        width: parent.width
        visible: popup.shownPage === "main" && popup.client.reachable && popup.client.rooms.length > 0
        SectionTitle { text: popup.strings.t("section.rooms") }
        Grid {
          id: roomGrid
          readonly property bool alone: popup.client.rooms.length === 1
          columns: alone ? 1 : 2
          spacing: Look.gap
          Repeater {
            model: popup.client.rooms
            RoomPill {
              required property var modelData
              width: roomGrid.alone ? column.width : Math.floor((column.width - roomGrid.spacing) / 2)
              glyph: modelData.personal ? "\u{F0004}" : "\u{F0849}"
              title: modelData.name
              busy: modelData.people.length > 0
              subtitle: busy
                  ? modelData.people.slice(0, 3).join(", ") + (modelData.people.length > 3 ? " +" + (modelData.people.length - 3) : "")
                  : popup.strings.t("room.empty")
              actionLabel: modelData.personal ? popup.strings.t("room.joinCopy") : popup.strings.t("join")
              onTriggered: {
                if (modelData.personal) Quickshell.execDetached(["wl-copy", modelData.url])
                popup.client.run(["tuple", "call", "join", "--switch", modelData.url])
                popup.widget.close()
              }
            }
          }
        }
      }

      Column {
        width: parent.width
        visible: popup.shownPage === "main" && popup.widget.prefs.showOffline && popup.client.reachable && popup.client.offlineContacts.length > 0
        SectionTitle { text: popup.strings.t("section.offline").arg(popup.client.offlineContacts.length) }
        RowGroup {
          Repeater {
            model: popup.client.offlineContacts
            ListRow {
              required property var modelData
              height: Style.space(44)
              title: modelData.name
              fade: 0.55
              lead: Avatar { name: modelData.name; source: modelData.avatar; anchors.centerIn: parent; size: Style.space(28) }
            }
          }
        }
      }
    }
  }
}
