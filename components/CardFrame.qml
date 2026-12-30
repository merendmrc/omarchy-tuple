import QtQuick
import QtQuick.Effects
import qs.Commons

// Gives Omarchy's PopupCard this card's own shape: a solid ground, round
// corners even when windows have none, and a soft shadow in the `room` left
// around it. PopupCard has no properties for these, so they are set on the
// surface it draws; if a later version draws it otherwise, `card` is null and
// the card keeps the shell's look.
Item {
  id: root
  property int room: 0
  readonly property Item card: {
    const surface = parent ? parent.parent : null
    return surface && "borderSpec" in surface && "radius" in surface ? surface : null
  }

  Binding { target: root.card; when: root.card !== null; property: "radius"; value: Look.cardRadius }
  Binding { target: root.card; when: root.card !== null; property: "color"; value: Look.surface }
  Binding { target: root.card ? root.card.anchors : null; when: root.card !== null; property: "margins"; value: root.room }

  RectangularShadow {
    parent: root.card ? root.card.parent : root
    visible: root.card !== null
    z: -1
    anchors.fill: parent
    anchors.margins: root.room
    radius: Look.cardRadius
    blur: root.room
    offset.y: Math.round(root.room / 4)
    color: "#73000000"
    // Comes and goes with the card.
    opacity: root.card ? root.card.opacity : 0
    scale: root.card ? root.card.scale : 1
    transformOrigin: root.card ? root.card.transformOrigin : Item.Center
  }
}
