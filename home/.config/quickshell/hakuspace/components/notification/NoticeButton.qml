import QtQuick
import "../../services"

// Кнопки без растягивания при наведении: видимая область совпадает с областью нажатия.
Rectangle {
    id: button
    property string label: ""
    property string hint: label
    property bool selected: false
    property bool closeIcon: false
    signal clicked()
    implicitWidth: closeIcon ? 34 : Math.ceil(caption.implicitWidth) + 22
    implicitHeight: 34
    radius: 11
    activeFocusOnTab: true
    color: pointer.pressed ? Qt.darker(Theme.accent, 1.18) : selected || pointer.containsMouse ? Theme.accent : Qt.alpha(Theme.accent, closeIcon ? 0.065 : 0.10)
    border.width: activeFocus ? 1 : 0
    border.color: Theme.accent
    opacity: enabled ? 1 : 0.45
    Accessible.role: Accessible.Button
    Accessible.name: hint
    Accessible.onPressAction: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()
    Text {
        id: caption
        anchors.centerIn: parent
        text: button.closeIcon ? '×' : button.label
        font.family: Theme.fontFamily; font.pixelSize: button.closeIcon ? 22 : 12; font.weight: Font.Medium
        color: button.selected || pointer.containsMouse ? Theme.onAccentColor : Theme.accent
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
