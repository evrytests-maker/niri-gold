import QtQuick
import "../../services"
Text {
    property bool heading: false
    width: parent.width; height: Math.max(26,implicitHeight)
    textFormat: Text.PlainText; wrapMode: Text.Wrap; verticalAlignment: Text.AlignVCenter
    color: heading ? Theme.accent : Theme.reading; font.family: Theme.fontFamily
    font.pixelSize: heading ? 15 : 13; font.bold: heading
}
