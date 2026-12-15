import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"
import "bar" as Bar
import "base"

PanelWindow {
    id: root

    required property var modelData
    screen: modelData
    // Полосу справа резервирует RoundedScreen. Дополнительная ширина нужна для всплывающих подсказок.
    anchors { top: true; bottom: true; right: true }
    implicitWidth: Math.min(root.modelData ? root.modelData.width : 580, Math.ceil(ScreenGeometry.contentLeftEdge + 500 + ScreenGeometry.borderThickness * 2))
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "hakuspace-rightbar"
    readonly property bool statusActive: BarTransitionState.hostActive ? (BarTransitionState.visualEdge === "left") : ChromeLayout.leftBarMode
    color: "transparent"
    visible: BarTransitionState.leftWindowMapped
    contentItem.visible: root.statusActive
    property Item quickStrip: null
    mask: Region {
        Region { x: root.width - bar.width; y: 0; width: root.statusActive ? bar.width : 0; height: root.height }
        Region {
            x: root.quickStrip ? root.quickStrip.x : 0; y: root.quickStrip ? root.quickStrip.y+root.quickStrip.ear : 0
            width: root.statusActive && root.quickStrip?.enabled ? root.quickStrip.width : 0
            height: root.quickStrip ? root.quickStrip.coreHeight : 0
        }
    }

    Rectangle {
        id: bar
        readonly property real goldRailWidth: root.width
        anchors.right: parent.right
        visible: root.statusActive
        width: ScreenGeometry.leftBarWidth
        height: parent.height
        color: Theme.surface
        Bar.LeftStatusModules {
            anchors.fill: parent
            screenName: root.modelData.name
            ownerWindow: root
            opacity: BarTransitionState.hostActive ? BarTransitionState.modulesOpacity : 1
        }
    }
    TooltipLayer {
        anchors.fill: parent
        // Отражается только геометрия раскрытия FlareHost, не панель и не ввод.
        transform: Scale { origin.x: width / 2; xScale: -1 }
        leftAttached: true
        screenName: root.modelData.name
    }
}
