import QtQuick
import Quickshell
import Quickshell.Io
import "../../services"
import "../../services/WM"
import "../top" as TopModules
import "LeftBarGeometry.js" as LeftBarGeometry

Item {
    id: root
    // Открытие меню и расположение системного блока настраиваются здесь:
    // ~/hakucfg/hikai/panel.jsonc. Если файл не читается, сохраняем последние рабочие значения.
    readonly property var options: PanelOptions.data
    readonly property bool statusAtTop: options.statusAtTop !== false
    // Каждому монитору — своё меню трея и свои точки привязки.
    required property string screenName
    required property var ownerWindow
    // При выборе обоев скрываем верхние кнопки только на этом экране.
    readonly property bool wallpaperWorkspaceActive: UiState.wallpaperWorkspaceActiveFor(screenName)
    readonly property bool wallpaperWorkspaceHidden: wallpaperWorkspaceActive && !UiState.wallpaperCloseRequested
    property real wallpaperOpacity: 1
    onWallpaperWorkspaceHiddenChanged: {
        wallpaperFade.stop()
        wallpaperFade.from = wallpaperOpacity
        if (wallpaperWorkspaceHidden) {
            wallpaperFade.to = 0
            wallpaperFade.restart()
        } else if (wallpaperWorkspaceActive) {
            wallpaperFade.to = 1
            wallpaperFade.restart()
        } else {
            wallpaperOpacity = 1
        }
    }
    onWallpaperWorkspaceActiveChanged: {
        if (!wallpaperWorkspaceActive) {
            wallpaperFade.stop()
            wallpaperOpacity = 1
        }
    }
    NumberAnimation {
        id: wallpaperFade
        target: root; property: "wallpaperOpacity"
        duration: HAnimation.slow
        easing.type: Easing.BezierSpline; easing.bezierCurve: HAnimation.tooltipCurve
    }
    readonly property bool navigationOpen: UiState.activePanel === "navigation" && UiState.navigationScreenName === screenName
    readonly property bool navigationVisualActive: UiState.navigationVisualScreenName === screenName
    readonly property bool navigationWorkspaceHidden: navigationOpen || (navigationVisualActive && !UiState.navigationWorkspaceReturnReady)
    onNavigationVisualActiveChanged: {
        if (!navigationVisualActive) return
        if (TooltipManager.activeBar === ownerWindow) TooltipManager.dismiss()
        trayController.closeTrayMenu()
        UiState.closeTrayMenuIfScreen(screenName)
    }
    readonly property var lanes: LeftBarGeometry.lanes(ScreenGeometry.leftbarUsableBottom(screenName),
        bugsSlot.visible ? (bugsSlot.y + bugsSlot.height) : (logoSlot.y + logoSlot.height),
        workspaces.visible ? workspaces.height + ScreenGeometry.leftModuleInset * 2 : 0,
        status.height + ScreenGeometry.leftModuleInset * 2, root.height,
        Math.max(12, ScreenGeometry.leftModuleGap), ScreenGeometry.leftModuleInset, Theme.fontSize)

    readonly property var trayActions: trayController
    TrayMenuController {
        id: trayController
        screenName: root.screenName
        ownerWindow: root.ownerWindow
    }

    // Для логотипа оставляем место и во время анимации меню.
    Item {
        id: logoSlot
        objectName: "leftbar-logo-slot"
        opacity: root.wallpaperOpacity
        enabled: !root.wallpaperWorkspaceActive
        y: ScreenGeometry.leftModuleInset
        width: parent.width
        height: ScreenGeometry.leftModuleTouchSize
        TopModules.Logo {
            anchors.centerIn: parent
            hoverAxis: "vertical"
            compactVisual: true
            hoverExpansion: 0
            iconFontSize: Theme.fontSize
            implicitWidth: implicitHeight
            screenName: root.screenName
        }
    }
    Item {
        id: bugsSlot
        objectName: "leftbar-bugs-slot"
        visible: ShellHealth.showIndicator
        opacity: (root.navigationWorkspaceHidden ? 0 : 1) * root.wallpaperOpacity
        enabled: visible && !root.navigationWorkspaceHidden && !root.wallpaperWorkspaceActive
        y: logoSlot.y + logoSlot.height + ScreenGeometry.leftModuleGap + 1
        width: parent.width
        height: visible ? ScreenGeometry.leftControlSlotHeight : 0
        TopModules.BugsGroup {
            anchors.centerIn: parent
            compact: true
            screenName: root.screenName
        }
    }
    Flickable {
        id: workspaceLane
        objectName: "leftbar-workspace-lane"
        property real navigationOpacity: 1
        opacity: (root.navigationWorkspaceHidden ? 0 : navigationOpacity) * root.wallpaperOpacity
        enabled: !root.navigationWorkspaceHidden && !root.wallpaperWorkspaceActive
        // Возвращаем рабочие столы после закрытия меню.
        Connections {
            target: root
            function onNavigationWorkspaceHiddenChanged() {
                workspaceReturn.stop()
                if (root.navigationWorkspaceHidden) workspaceLane.navigationOpacity = 0
                else if (root.navigationVisualActive) workspaceReturn.restart()
                else workspaceLane.navigationOpacity = 1
            }
            function onNavigationVisualActiveChanged() {
                if (root.navigationVisualActive) return
                workspaceReturn.stop()
                workspaceLane.navigationOpacity = 1
            }
        }
        NumberAnimation {
            id: workspaceReturn
            target: workspaceLane; property: "navigationOpacity"
            from: 0; to: 1; duration: HAnimation.effects
            easing.type: Easing.BezierSpline; easing.bezierCurve: HAnimation.effectsCurve
        }
        y: root.statusAtTop ? root.lanes.endY - height : root.lanes.upperY
        width: parent.width
        height: root.lanes.upperHeight
        contentHeight: workspaces.height + ScreenGeometry.leftModuleInset * 2
        contentWidth: width
        clip: true
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        TopModules.Workspaces {
            id: workspaces
            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            hoverAxis: "vertical"
            vertical: true
            implicitWidth: ScreenGeometry.leftModuleTouchSize
            screenName: root.screenName
            visible: ShellSettingsStore.showWorkspaces && WM.supported && items.length > 0
        }
    }
    // На свободном месте между индикаторами и рабочими столами — ручка самого HakuMenu.
    Item {
        id: handle
        readonly property real startY: (root.statusAtTop ? bottomLane.y + bottomLane.height : workspaceLane.y + workspaceLane.height) + 10
        readonly property real stopY: (root.statusAtTop ? workspaceLane.y : bottomLane.y) - 10
        readonly property real centerY: Math.round(y + height / 2)
        readonly property bool opened: UiState.activePanel === "hakumenu" && UiState.hakuMenuScreenName === root.screenName
        readonly property bool hovered: hit.containsMouse
        readonly property bool autoOpen: root.options.menuOnHover ?? (ShellSettingsStore.hakuMenuOpenTrigger !== "click")
        readonly property string page: ["general", "theme", "drun"].includes(root.options.menuPage) ? root.options.menuPage : "drun"
        property string registeredName: ""
        Component.onCompleted: {
            registeredName = root.screenName
            UiState.registerMenuHandle(registeredName, handle)
        }
        Component.onDestruction: {
            if (UiState.sideHandles[registeredName] === handle) UiState.registerMenuHandle(registeredName, null)
        }
        width: parent.width
        height: Math.max(0, Math.min(92, stopY - startY))
        y: Math.round(Math.max(startY, Math.min(stopY - height, (parent.height - height) / 2)))
        visible: height > 30 && !root.wallpaperWorkspaceActive
        function openMenu() {
            runningPopup.shown = false
            TooltipManager.dismiss()
            UiState.openHakuMenu(root.screenName, page, "edge")
        }
        // Небольшая золотая ручка вместо вертикальной полосы ярлыков.
        Rectangle {
            anchors.centerIn: parent
            width: 23; height: Math.min(handle.height, 82); radius: width / 2
            color: handle.opened || handle.hovered || runningPopup.shown ? Theme.accent : Qt.alpha(Theme.accent, 0.12)
            Behavior on color { ColorAnimation { duration: 130 } }
            Column {
                anchors.centerIn: parent; spacing: 5
                Repeater {
                    model: 3
                    Rectangle { width: 4; height: 4; radius: 2; color: handle.opened || handle.hovered || runningPopup.shown ? Theme.onAccentColor : Theme.accent }
                }
            }
        }
        Timer {
            id: openDelay
            interval: PanelOptions.delay
            onTriggered: if (handle.hovered && !handle.opened && !UiState.activePanel && !LockState.locked) runningPopup.shown = true
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
            onEntered: if (handle.autoOpen && !handle.opened) openDelay.restart()
            onExited: openDelay.stop()
            onPressed: openDelay.stop()
            onClicked: {
                if (!handle.opened) handle.openMenu()
                else UiState.closeHakuMenu()
            }
        }
    }
    // Список не занимает места на панели. Клик по трём точкам открывает поиск.
    RunningPopup {
        id: runningPopup
        output: root.ownerWindow.screen
        trigger: handle
        delay: PanelOptions.leave
    }
    // Сверху вниз: уведомления, сеть, яркость, громкость и аккумулятор. Ниже — трей и часы.
    Flickable {
        id: bottomLane
        objectName: "leftbar-bottom-lane"
        y: root.statusAtTop ? root.lanes.upperY : root.lanes.bottomY
        width: parent.width
        height: root.lanes.bottomHeight
        contentWidth: width
        contentHeight: status.height + ScreenGeometry.leftModuleInset * 2
        onContentHeightChanged: contentY = root.statusAtTop ? 0 : Math.max(0, contentHeight - height)
        onHeightChanged: contentY = root.statusAtTop ? 0 : Math.max(0, contentHeight - height)
        clip: true
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        Column {
            id: status
            anchors.horizontalCenter: parent.horizontalCenter
            y: ScreenGeometry.leftModuleInset
            spacing: ScreenGeometry.leftModuleGap
            TopModules.NotificationGroup {
                anchors.horizontalCenter: parent.horizontalCenter
                compact: true
                screenName: root.screenName
                visible: ShellSettingsStore.showNotifications
            }
            GoldStatus {
                id: controls
                host: root.ownerWindow
                output: root.ownerWindow.screen
                trayController: root.trayActions
                visible: ShellSettingsStore.showQuickControls
                anchors.horizontalCenter: parent.horizontalCenter
                gap: Math.max(2, Math.min(12, Number(root.options.statusGap ?? 5)))
            }
            TrayDrawer {
                objectName: "tray-module"
                anchors.horizontalCenter: parent.horizontalCenter
                visible: ShellSettingsStore.showTray
                menuOpenItem: UiState.trayMenu ? UiState.trayMenu.item : trayController.trayMenuItem
                onMenuRequested: (item, anchor) => trayController.requestTrayMenu(item, anchor)
            }
            TopModules.DrawerOptionsGroup {
                objectName: "drawer-options-module"
                vertical: true
                anchors.horizontalCenter: parent.horizontalCenter
                requested: ShellSettingsStore.showDrawerOptions
                screenName: root.screenName
            }
            TopModules.ClockGroup {
                anchors.horizontalCenter: parent.horizontalCenter
                vertical: true
                visible: ShellSettingsStore.showClock
            }

        }
    }
}
