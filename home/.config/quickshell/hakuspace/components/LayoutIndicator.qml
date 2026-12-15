import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"

PanelWindow {
    id: osd
    implicitWidth: 96
    implicitHeight: 60
    color: 'transparent'
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: 'hakuspace-layout'
    mask: Region {}
    visible: !LockState.locked && (hide.running || badge.opacity > 0)
    Connections {
        target: PanelOptions
        function onLayoutFeedback(code) {
            if (LockState.locked || hide.interval === 0) return
            label.text = code
            hide.restart()
        }
    }
    Timer {
        id: hide
        interval: PanelOptions.num('layoutTime', 800, 0, 3000)
    }
    Rectangle {
        id: badge
        anchors.fill: parent
        radius: Theme.largeRadius
        color: Qt.alpha(Theme.surface, PanelOptions.alpha)
        opacity: hide.running ? 1 : 0
        scale: 0.9 + opacity * 0.1
        Behavior on opacity { NumberAnimation { duration: HAnimation.fast; easing.type: Easing.OutCubic } }
        Text {
            id: label
            anchors.centerIn: parent
            font.family: Theme.fontFamily
            font.pixelSize: 26
            font.bold: true
            color: Theme.accent
        }
    }
}
