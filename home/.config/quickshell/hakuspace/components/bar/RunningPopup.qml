import QtQuick
import QtQuick.Controls as QQC
import Quickshell
import Quickshell.Wayland
import "../../services"

// Список существует только во время наведения. Фокус клавиатуры не отбирается.
PanelWindow {
    id: popup
    required property var output
    required property Item trigger
    property int delay: 270
    property bool shown: false
    property real reveal: shown ? 1 : 0
    Behavior on reveal { NumberAnimation { duration: PanelOptions.duration; easing.bezierCurve: HAnimation.effectsCurve } }
    property var selected: null
    readonly property bool inside: trigger.hovered || pointer.hovered
    readonly property var apps: {
        let rows = []
        if (shown || reveal > 0) for (let app of DockApps.runningGroups) {
            if (/^(cava(underbar)?|mpvpaper|swaybg|xwayland-satellite|org\.quickshell|quickshell|hakuspace(-.*)?)$/i.test(app.appId)) continue
            for (let win of app.windows) {
                if (!win || (!win.title && !app.appId)) continue
                rows.push({win:win, app:app, icon:app.icon, active:win.activated, name:app.name, title:win.title || app.name})
            }
        }
        return rows
    }
    onAppsChanged: if (selected && !apps.some(r => r.win === selected)) selected = null
    function act(win, close) {
        if (!win) return
        if (close) win.close()
        else { win.minimized = false; win.activate(); shown = false }
        selected = null
    }
    screen: output
    anchors { right: true; top: true }
    margins.right: Math.round(ScreenGeometry.leftBarWidth)
    margins.top: Math.round(Math.max(8, Math.min(trigger.centerY - implicitHeight / 2, (output ? output.height : 800) - implicitHeight - 8)))
    implicitWidth: Math.min(PanelOptions.num("runningWidth",310,240,480), Math.max(130, (output ? output.width : 800) - ScreenGeometry.leftBarWidth - 10))
    implicitHeight: Math.round(Math.min((output ? output.height : 800) * 0.65, 58 + (selected ? 42 : 0) + Math.max(1,apps.length) * 44))
    color: "transparent"
    visible: (shown || reveal > 0) && !!output
    mask: Region { width: popup.shown ? popup.implicitWidth : 0; height: popup.implicitHeight }
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hakuspace-running-apps"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    onInsideChanged: {
        if (inside) hide.stop()
        else if (shown) hide.restart()
    }
    onShownChanged: {
        PanelOptions.runningOpen = shown
        if (!shown) { hide.stop(); selected = null }
        else if (!inside) hide.restart()
    }
    Timer { id: hide; interval: popup.delay; onTriggered: if (!popup.inside) popup.shown = false }
    Connections { target: LockState; function onLockedChanged() {if (LockState.locked) popup.shown=false} }
    Connections { target: PanelOptions; function onControlOpenChanged() {if (PanelOptions.controlOpen) popup.shown=false} }
    Connections {
        target: UiState
        function onActivePanelChanged() { if (UiState.activePanel) popup.shown = false }
    }
    HoverHandler { id: pointer }
    Rectangle {
        id: card
        width: popup.implicitWidth; height: popup.implicitHeight
        x: Math.round(width * (1 - popup.reveal)); opacity: popup.reveal
        color: Qt.alpha(Theme.surface, PanelOptions.alpha); radius: Theme.largeRadius
        topRightRadius: 0; bottomRightRadius: 0

        Text {
            x: 18; y: 13; text: "Запущенные программы"
            font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; color: Theme.accent
        }
        Text {
            x: 18; y: 55; text: "Нет открытых окон"; visible: !popup.apps.length
            font.family: Theme.fontFamily; font.pixelSize: 13; color: Theme.fgMuted
        }
        ListView {
            id: list
            anchors.fill: parent; anchors.margins: 10; anchors.topMargin: 42; anchors.bottomMargin: popup.selected ? 52 : 10
            clip: true; boundsBehavior: Flickable.StopAtBounds; currentIndex: -1
            model: popup.apps
            delegate: Item {
                id: row
                required property var modelData
                width: list.width; height: 44
                Rectangle {
                    anchors.fill: parent; anchors.margins: 2; radius: Theme.radius
                    color: hit.containsMouse ? Theme.accent : row.modelData.active ? Qt.alpha(Theme.accent,0.12) : "transparent"
                }
                Image {
                    id: icon
                    anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter
                    width: PanelOptions.icon + 4; height: width; sourceSize: Qt.size(32,32); fillMode: Image.PreserveAspectFit
                    source: {
                        var name = row.modelData.icon || "application-x-executable"
                        if (name.startsWith("/")) return "file://" + name
                        if (name.startsWith("file://") || name.startsWith("image://")) return name
                        return Quickshell.iconPath(name, "application-x-executable")
                    }
                }
                Text {
                    anchors.left: icon.right; anchors.leftMargin: 12; anchors.right: count.left; anchors.rightMargin: 5
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.title; textFormat: Text.PlainText; elide: Text.ElideRight
                    font.family: Theme.fontFamily; font.pixelSize: 14; color: hit.containsMouse ? Theme.onAccentColor : row.modelData.active ? Theme.accent : Theme.reading
                }
                Text {
                    id: count
                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData.active ? "●" : ""
                    font.family: Theme.fontFamily; font.pixelSize: 12; color: hit.containsMouse ? Theme.onAccentColor : Theme.accent
                }
                MouseArea {
                    id: hit; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    onClicked: event => {
                        let win = row.modelData.win
                        if (event.button === Qt.RightButton) popup.selected = popup.selected === win ? null : win
                        else popup.act(win, event.button === Qt.MiddleButton)
                    }
                    QQC.ToolTip {
                        delay: 500; visible: hit.containsMouse && popup.shown && !popup.selected
                        contentItem: Text { text: row.modelData.name; textFormat: Text.PlainText; color: Theme.fg; font.family: Theme.fontFamily }
                        background: Rectangle { color: Theme.surface; radius: Theme.radius }
                    }
                }
            }
        }
        Row {
            anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 10; visible: !!popup.selected
            Repeater {
                model: ["Перейти", "Закрыть"]
                delegate: ControlButton {
                    required property int index
                    required property string modelData
                    width: card.width/2 - 12; label: modelData
                    onTapped: popup.act(popup.selected, index === 1)
                }
            }
        }
    }
}
