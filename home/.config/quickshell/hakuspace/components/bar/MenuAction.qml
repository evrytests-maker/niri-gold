import QtQuick
import "../../services"
import "../motion" as Motion

Motion.MorphButton {
    id: button
    property string icon
    property string label
    property string endMark
    property bool active: false
    property bool filled: false
    width: parent.width
    height: icon ? 42 : 36
    radius: Theme.radius
    idleColor: filled ? Theme.accent : 'transparent'
    hoverColor: Theme.accent
    pressedColor: Theme.accent
    foregroundColor: filled ? Theme.onAccentColor : active ? Theme.accent : Theme.fg
    hoverScaleDelta: Theme.hakuMenuHoverScaleDelta
    pressScaleDelta: 0.012
    Accessible.name: label || text
    Text {
        x: 7; anchors.verticalCenter: parent.verticalCenter
        text: button.icon
        font.family: Theme.fontFamily; font.pixelSize: PanelOptions.icon
        color: button.foreground
    }
    Text {
        x: button.icon ? 40 : 9
        width: Math.max(0, parent.width - x - end.width - 14)
        anchors.verticalCenter: parent.verticalCenter
        text: button.label; textFormat: Text.PlainText; elide: Text.ElideRight
        font.family: Theme.fontFamily; font.pixelSize: 14; color: button.foreground
    }
    Text {
        id: end
        anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
        text: button.endMark; font.family: Theme.fontFamily; font.pixelSize: 13
        color: button.foreground
    }
}
