pragma Singleton
import QtQuick
import qs.Commons
import qs.Commons as Commons

// The card's surfaces, type and shape. Colors come from the theme's popup
// colors; the shapes are the card's own, whatever the window corners are.
QtObject {
  readonly property color fg: Commons.Color.popups.text
  // Always solid. A see-through theme counts on what is behind being blurred,
  // which the compositor does for the bar but not for cards opened from it, so
  // the windows underneath would show through the text.
  readonly property color surface: Qt.alpha(Commons.Color.popups.background, 1)
  readonly property color raised: mix(0.07)
  readonly property color hover: mix(0.13)
  readonly property color control: mix(0.18)
  readonly property color controlHover: mix(0.25)

  readonly property int title: Style.fontPx(1.75)
  readonly property int heading: Style.fontPx(1.42)
  readonly property int text: Style.fontPx(1.25)
  readonly property int small: Style.fontPx(1.083)

  // Corners inside one another share a center: outer = inner + padding.
  readonly property int padding: Style.space(12)
  readonly property int gap: Style.space(8)
  readonly property int radius: Style.space(16)
  readonly property int cardRadius: radius + padding

  // Names and sentences read better in a proportional font than in the bar's
  // monospace one, which still draws the icons.
  readonly property string sans: {
    const installed = Qt.fontFamilies()
    for (const f of ["Adwaita Sans", "Inter", "Cantarell", "Noto Sans"])
      if (installed.indexOf(f) >= 0) return f
    return "sans-serif"
  }

  // The surface with some of the text color in it: lighter on dark themes,
  // darker on light ones.
  function mix(amount) {
    const a = surface, b = fg
    return Qt.rgba(a.r + (b.r - a.r) * amount, a.g + (b.g - a.g) * amount, a.b + (b.b - a.b) * amount, 1)
  }

  // Text that reads on a solid `c`.
  function onColor(c) {
    return c.r * 0.299 + c.g * 0.587 + c.b * 0.114 > 0.6 ? "#1c1c1e" : "#ffffff"
  }
}
