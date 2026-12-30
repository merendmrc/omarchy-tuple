import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import "components"

// The plugin's settings, and Tuple's own.
Column {
  id: root
  required property var card
  readonly property var prefs: card.widget.prefs
  readonly property var tuple: card.widget.tupleSettings
  readonly property var updates: card.widget.updates
  function t(key) { return card.strings.t(key) }

  Component.onCompleted: if (card.client.reachable) tuple.load()

  SectionTitle { text: root.t("set.calls"); topPadding: Style.space(4) }
  RowGroup {
    SettingRow {
      title: root.t("set.ring")
      Switch { checked: root.prefs.ring; interactive: !root.prefs.quiet; onToggled: root.prefs.set("ring", !root.prefs.ring) }
    }
    SettingRow {
      title: root.t("set.quiet"); note: root.t("set.quietSub")
      Switch { checked: root.prefs.quiet; onToggled: root.prefs.set("quiet", !root.prefs.quiet) }
    }
    SettingRow {
      visible: root.tuple.has("start-calls-muted")
      title: root.t("set.muted")
      Switch {
        checked: root.tuple.values["start-calls-muted"] === "1"
        onToggled: root.tuple.set("start-calls-muted", checked ? "0" : "1")
      }
    }
    ActionRow {
      glyph: "\u{F057E}"; title: root.t("set.audio")
      onTriggered: {
        root.card.widget.close()
        Quickshell.execDetached(["omarchy-shell", "shell", "summon", "omarchy.audio", "{}"])
      }
    }
  }

  SectionTitle { visible: sharing.visible; text: root.t("set.sharing") }
  RowGroup {
    id: sharing
    visible: root.tuple.has("overlay") || root.tuple.has("guest-mode") || root.tuple.has("capture")
    SettingRow {
      visible: root.tuple.has("overlay")
      title: root.t("set.overlay"); note: root.t("set.overlaySub")
      Switch { checked: root.tuple.values["overlay"] === "1"; onToggled: root.tuple.set("overlay", checked ? "0" : "1") }
    }
    SettingRow {
      visible: root.tuple.has("guest-mode")
      title: root.t("set.guest")
      Segmented {
        options: [{ value: "control", label: root.t("set.guestControl") }, { value: "annotation", label: root.t("set.guestDraw") }]
        value: root.tuple.values["guest-mode"] || ""
        onChosen: v => root.tuple.set("guest-mode", v)
      }
    }
    SettingRow {
      visible: root.tuple.has("capture")
      title: root.t("set.capture")
      Segmented {
        options: [{ value: "auto", label: root.t("set.captureAuto") }, { value: "x11", label: "X11" }, { value: "portal", label: "Portal" }]
        value: root.tuple.values["capture"] || ""
        onChosen: v => root.tuple.set("capture", v)
      }
    }
  }

  SectionTitle { text: root.t("set.card") }
  RowGroup {
    SettingRow {
      title: root.t("set.showOffline")
      Switch { checked: root.prefs.showOffline; onToggled: root.prefs.set("showOffline", !root.prefs.showOffline) }
    }
  }

  SectionTitle { visible: about.visible; text: root.t("set.updates") }
  RowGroup {
    id: about
    visible: root.card.client.installed
    SettingRow {
      title: root.t("set.checkUpdates")
      Switch { checked: root.prefs.checkUpdates; onToggled: root.prefs.set("checkUpdates", !root.prefs.checkUpdates) }
    }
    SettingRow {
      visible: root.card.client.version !== ""
      title: root.card.versionName(root.card.client.version)
      note: root.updates.checking ? root.t("update.checking")
          : root.updates.available !== "" ? root.t("update.newer").arg(root.card.versionName(root.updates.available))
          : root.updates.failed ? root.t("update.failed")
          : root.updates.latest !== "" ? root.t("update.latest") : root.t("update.current")
      PillAction {
        height: Style.space(32)
        textSize: Look.small
        width: implicitWidth
        fill: root.updates.available !== "" ? Commons.Color.accent : Look.control
        usable: !root.updates.checking && (root.updates.available === "" || root.card.idle)
        label: root.updates.available !== "" ? root.t("update.now") : root.t("update.check")
        onTriggered: root.updates.available !== "" ? root.card.widget.install() : root.updates.check()
      }
    }
  }
}
