import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"
import "notification"

// Собственное окно рядом с панелью. Без зеркальных координат и перекрытия колокольчика.
PanelWindow {
    id: root
    required property var modelData
    readonly property bool panelOpen: UiState.activePanel === 'notifications' && UiState.notificationPanel?.screenName === modelData.name
    property real reveal: 0
    Component.onCompleted: { opened(); Qt.callLater(()=>reveal=Qt.binding(()=>panelOpen?1:0)) }
    Behavior on reveal { NumberAnimation { duration: PanelOptions.toast; easing.type:Easing.OutCubic } }
    readonly property bool releaseReady: !panelOpen && reveal===0
    screen: modelData
    mask: Region { width: root.panelOpen ? root.width : 0; height:root.height }
    visible: !releaseReady
    anchors { right: true; top: true }
    margins.right: Math.round(ScreenGeometry.leftBarWidth)
    margins.top: Math.round(ScreenGeometry.topChromeHeight + 12)
    implicitWidth: Math.ceil(center.implicitWidth + 28)
    implicitHeight: Math.ceil(center.implicitHeight + 24)
    color: 'transparent'
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    WlrLayershell.namespace: 'hakuspace-notification-center'
    WlrLayershell.layer: ShellTransitionState.chromeOverlayLayer
    WlrLayershell.keyboardFocus: panelOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    function opened() {
        if (!panelOpen) return
        NotificationStore.hidePopups()
        center.forceActiveFocus()
    }
    onPanelOpenChanged: if (panelOpen) Qt.callLater(opened)

    Rectangle {
        width:parent.width; height:parent.height; x:width*(1-root.reveal); opacity:root.reveal
        radius:Theme.largeRadius; topRightRadius:0; bottomRightRadius:0; color:Qt.alpha(Theme.surface,PanelOptions.alpha)
        NotificationCenterContent {
            id: center
            anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; anchors.topMargin: 10; anchors.bottomMargin: 14
            maxWidth: Math.max(1, root.modelData.width - root.margins.right - 45)
            maxHeight: Math.min(652,root.modelData.height - root.margins.top - 50 - ScreenGeometry.bottomInset)
            focus: true
            Keys.onEscapePressed: UiState.closeNotifications()
            Shortcut { sequence: 'Escape'; enabled: root.panelOpen; onActivated: UiState.closeNotifications() }
        }
    }
}
