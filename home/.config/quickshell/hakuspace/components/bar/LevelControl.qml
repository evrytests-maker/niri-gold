import QtQuick
import "../../services"
Item {
    id: root
    property string glyph
    property real value: 0
    property int step: 2
    property int minimum: 0
    property int maximum: 100
    property string unit: '%'
    property bool glyphButton:false
    property bool highlighted:false
    readonly property bool dragging:ma.pressed
    signal glyphClicked()
    signal adjust(int amount)
    width: parent.width; height: 36
    Rectangle {
        id: symbol; width:32; height:32; radius:Theme.radius;anchors.verticalCenter:parent.verticalCenter
        color:root.highlighted||iconHit.containsMouse?Theme.accent:'transparent'
        Behavior on color {ColorAnimation{duration:HAnimation.buttonHoverDuration}}
        Text {
            anchors.centerIn:parent;text:root.glyph
            color:root.highlighted||iconHit.containsMouse?Theme.onAccentColor:Theme.accent
            font.family:Theme.fontFamily;font.pixelSize:PanelOptions.icon
        }
        MouseArea {
            id:iconHit;anchors.fill:parent;enabled:root.glyphButton;hoverEnabled:true;cursorShape:Qt.PointingHandCursor
            onClicked:root.glyphClicked()
        }
    }
    MouseArea {
        id: wheelPad
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: e=>{if(e.angleDelta.y)ma.set(root.value+(e.angleDelta.y>0?root.step:-root.step))}
    }
    Rectangle {
        id: line
        x: 44; width: root.width - x - valueText.width - 14; height: ma.containsMouse || ma.pressed ? 8 : 6
        anchors.verticalCenter: parent.verticalCenter; radius: height/2
        color: Qt.alpha(Theme.accent,0.2)
        Behavior on height { NumberAnimation { duration: HAnimation.buttonHoverDuration } }
        Rectangle {
            height: parent.height; radius: parent.radius; color: Theme.accent
            width: parent.width * Math.min(1,Math.max(0,(root.value-root.minimum)/(root.maximum-root.minimum)))
            Behavior on width { enabled: !ma.pressed; NumberAnimation { duration: HAnimation.fast } }
            Rectangle { x: parent.width-width/2; anchors.verticalCenter: parent.verticalCenter; width: 12; height: 12; radius: 6; color: Theme.accent }
        }
    }
    Text {
        id: valueText; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        width: root.unit==='%' ? 40 : 60; horizontalAlignment: Text.AlignRight
        text: root.value<0?'—':Math.round(root.value)+root.unit; color: Theme.fg
        font.family: Theme.fontFamily; font.pixelSize: 14
    }
    MouseArea {
        id: ma; x:line.x-6; width:line.width+12; height:root.height; preventStealing: true; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onWheel:e=>{if(e.angleDelta.y)set(root.value+(e.angleDelta.y>0?root.step:-root.step))}
        function set(v) { root.adjust(Math.max(root.minimum,Math.min(root.maximum,Math.round(v)))) }
        function at(px) { set(root.minimum+(px-6)*(root.maximum-root.minimum)/line.width) }
        onPressed: e => at(e.x)
        onPositionChanged: e => { if (pressed) at(e.x) }

    }
}
