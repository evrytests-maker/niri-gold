import QtQuick
import "../../services"
import "../top" as TopModules

Item {
    id: drawer
    property var menuOpenItem: null
    signal menuRequested(var item, var anchor)
    readonly property bool autoHide: PanelOptions.data.trayAutoHide !== false
    readonly property bool available: icons.implicitHeight > 0
    property bool opened: false
    readonly property bool held: !!menuOpenItem || pointer.hovered
    readonly property bool expanded: available && (!autoHide || opened || !!menuOpenItem)
    readonly property int handleSize: autoHide && available ? 26 : 0
    width: ScreenGeometry.leftBarWidth
    height: handleSize + viewport.height
    function reload() { icons.reload() }
    function sync() {
        showDelay.stop()
        hideDelay.stop()
        if (!available || !autoHide || !visible || LockState.locked) { opened=false; return }
        if (menuOpenItem) opened=true
        else if (pointer.hovered && !opened) showDelay.start()
        else if (!held && opened) hideDelay.start()
    }
    onHeldChanged: sync()
    onAvailableChanged: sync()
    onAutoHideChanged: sync()
    onVisibleChanged: sync()
    Connections { target: LockState; function onLockedChanged() { drawer.sync() } }
    Timer {
        id: showDelay; interval: PanelOptions.delay
        onTriggered: if (drawer.held && !LockState.locked) drawer.opened=true
    }
    Timer {
        id: hideDelay; interval: PanelOptions.leave
        onTriggered: if (!drawer.held) drawer.opened=false
    }
    HoverHandler { id: pointer }
    Item {
        width:parent.width; height:drawer.handleSize;visible:height>0
        Text {
            anchors.centerIn:parent; text:''; color:pointer.hovered || drawer.expanded ? Theme.accent : Theme.fgDim
            font.family:Theme.fontFamily; font.pixelSize:PanelOptions.icon
            rotation:drawer.expanded ? 180 : 0
            Behavior on rotation { NumberAnimation {duration:PanelOptions.duration; easing.type:Easing.OutCubic} }
        }
        MouseArea {
            anchors.fill:parent;cursorShape:Qt.PointingHandCursor
            onClicked: {
                showDelay.stop();hideDelay.stop()
                if (drawer.menuOpenItem) UiState.closeTrayMenu()
                drawer.opened=!drawer.opened
            }
        }
    }
    Item {
        id:viewport
        width:parent.width;y:drawer.handleSize
        height:drawer.expanded ? icons.implicitHeight : 0
        clip:true;enabled:drawer.expanded
        Behavior on height {NumberAnimation{duration:PanelOptions.duration;easing.type:Easing.OutCubic}}
        TopModules.TrayGroup {
            id:icons;vertical:true;anchors.horizontalCenter:parent.horizontalCenter
            menuOpenItem:drawer.menuOpenItem
            onMenuRequested:(item,anchor)=>drawer.menuRequested(item,anchor)
        }
    }
}
