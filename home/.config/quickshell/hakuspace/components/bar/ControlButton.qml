import QtQuick
import "../../services"
Rectangle {
    id: root
    property string label
    property bool selected: false
    signal tapped()
    height: 36; width: parent.width; radius: Theme.radius
    color: ma.containsMouse ? Theme.accent : selected ? Qt.alpha(Theme.accent,0.14) : 'transparent'
    Behavior on color { ColorAnimation { duration: HAnimation.buttonHoverDuration } }
    Text {
        anchors.fill: parent; anchors.leftMargin: 9; anchors.rightMargin: 9
        text: root.label; textFormat: Text.PlainText; elide: Text.ElideRight
        font.family: Theme.fontFamily; font.pixelSize: 14; verticalAlignment: Text.AlignVCenter
        color: ma.containsMouse ? Theme.onAccentColor : root.selected ? Theme.accent : Theme.reading
    }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.tapped() }
}
