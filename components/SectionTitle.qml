import QtQuick
import qs.Commons

Label {
  width: parent ? parent.width : 0
  font.pixelSize: Style.font.caption
  font.bold: true
  font.letterSpacing: 0.8
  font.capitalization: Font.AllUppercase
  opacity: 0.5
  leftPadding: Style.space(4)
  topPadding: Style.space(10)
  bottomPadding: Style.space(4)
}
