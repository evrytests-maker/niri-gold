import QtQuick
import Quickshell
import Quickshell.Wayland
import "../services"
import "notification"
import "flare" as Flare

PanelWindow {
    id: root
    required property var modelData
    readonly property var notices: NotificationStore.popupForScreen(modelData.name)
    readonly property bool side: ChromeLayout.leftBarMode
    property real reveal: 0
    property real lastHeight: 1
    readonly property bool releaseReady: !notices.length && reveal===0
    function updateReveal() { reveal=notices.length ? 1 : 0 }
    Component.onCompleted: Qt.callLater(updateReveal)
    onNoticesChanged: Qt.callLater(updateReveal)
    Behavior on reveal { NumberAnimation { duration:PanelOptions.toast; easing.type:Easing.OutCubic } }
    screen: modelData
    anchors { top:true;right:root.side }
    margins.right: side ? Math.round(ScreenGeometry.leftBarWidth) : 0
    margins.top: Math.round(ScreenGeometry.topChromeHeight+2)
    implicitWidth: Math.min(PanelOptions.num('noticeWidth',390,320,500),modelData.width-margins.right-12)
    implicitHeight: Math.ceil(Math.min(modelData.height-margins.top-6,lastHeight+2*ear))
    readonly property int ear: Math.ceil(Theme.hugRadius+5)
    visible: !releaseReady && lastHeight>1
    color:'transparent'; exclusionMode:ExclusionMode.Ignore; exclusiveZone:0
    WlrLayershell.layer: ShellTransitionState.chromeOverlayLayer
    WlrLayershell.namespace:'hakuspace-notification-popup-content'
    WlrLayershell.keyboardFocus:WlrKeyboardFocus.None
    mask:Region { x:Math.round(stack.x); y:root.ear; width:root.notices.length?stack.width:0; height:stack.height }
    Flare.FlareSurface {
        visible:root.side;attach:Flare.FlareHost.Left
        x:root.implicitWidth; start:root.ear;end:root.implicitHeight-root.ear
        currentHeight:root.implicitWidth*root.reveal; bounds:({start:0,end:root.implicitHeight})
        transform: Matrix4x4 {matrix:Qt.matrix4x4(0,-1,0,0,1,0,0,0,0,0,1,0,0,0,0,1)}
        surfaceColor: Qt.alpha(Theme.surface,PanelOptions.alpha)
    }
    Rectangle { visible:!root.side; anchors.fill:stack; color:Theme.surface;radius:Theme.largeRadius }
    ListView {
        id:stack; width:root.implicitWidth; height:Math.max(1,root.implicitHeight-2*root.ear)
        x:root.side?Math.round(width*(1-root.reveal)):0; y:root.ear; opacity:root.reveal
        clip:true; boundsBehavior:Flickable.StopAtBounds; currentIndex:-1
        onContentHeightChanged: if(contentHeight>0) root.lastHeight=contentHeight
        model: ScriptModel {values:root.notices;objectProp:'key';comparisonMode:ObjectComparison.Structure}
        add: Transition {NumberAnimation {property:'opacity';from:0.35;to:1;duration:PanelOptions.toast; easing.type:Easing.OutCubic}}
        remove: Transition {NumberAnimation {property:'opacity';to:0;duration:PanelOptions.toast}}
        displaced: Transition {NumberAnimation {property:'y';duration:PanelOptions.toast;easing.type:Easing.OutCubic}}
        delegate: NotificationCard {
            required property var modelData
            record:modelData; width:stack.width;compact:true
        }
    }
}
