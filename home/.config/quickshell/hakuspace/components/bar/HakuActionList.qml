import QtQuick
import Quickshell
import "../../services"
import "../motion" as Motion

// HakuMenu GeneralList. The popup's outer Flickable owns scrolling.
Item {
    id: root
    required property var visibleItems
    signal activate(var entry)
    readonly property color rowHoverColor: Theme.surfaceSubtle(1.35)
    readonly property real itemGap: Math.max(3, Math.round(Theme.gap * 0.35) + 1)
    readonly property real rowHeight: Math.max(46, Theme.fontSize * 3.0)
    width: parent.width
    visible: generalList.count > 0
    implicitHeight: generalList.count * rowHeight + Math.max(0, generalList.count - 1) * itemGap + 2 * Theme.gap

    ListView {
        id: generalList
        anchors.fill: parent
        anchors.margins: Theme.gap
        anchors.leftMargin: Math.max(Theme.gap, Math.ceil(parent.width * Theme.hakuMenuHoverScaleDelta / 2))
        anchors.rightMargin: anchors.leftMargin
        interactive: false
        clip: false
        spacing: root.itemGap
        boundsBehavior: Flickable.StopAtBounds
        currentIndex: count > 0 ? 0 : -1
        // Signal strength and profile changes must not destroy the selected row.
        model: ScriptModel { values: root.visibleItems.map((entry, index) => index) }
        onCurrentIndexChanged: {
            if (currentIndex < 0)
                selectionPill.targetItem = null;
        }

        Motion.SelectionPill {
            id: selectionPill
            parent: generalList.contentItem
            z: 0
            normalColor: Theme.accent
            scale: targetItem ? targetItem.scale : 1.0
            transformOrigin: Item.Center
        }

        delegate: Item {
            id: rowWrap
            required property int index
            readonly property var modelData: root.visibleItems[index] || {
                label: ""
            }
            width: generalList.width
            height: root.rowHeight
            z: 1

            Motion.MorphButton {
                id: row
                anchors.fill: parent
                interactive: false
                externalHovered: rowInput.containsMouse
                externalPressed: rowInput.pressed
                radius: Theme.radius
                selected: generalList.currentIndex === rowWrap.index
                selectedOverridesHover: true
                idleColor: "transparent"
                hoverColor: (selected || focused) ? "transparent" : root.rowHoverColor
                pressedColor: (selected || focused) ? "transparent" : root.rowHoverColor
                selectedColor: "transparent"
                foregroundColor: Theme.fg
                hoverForegroundColor: (selected || focused) ? Theme.onAccentColor : Theme.fg
                pressedForegroundColor: (selected || focused) ? Theme.onAccentColor : Theme.fg
                selectedForegroundColor: Theme.onAccentColor
                hoverScaleDelta: Theme.hakuMenuHoverScaleDelta
                pressScaleDelta: 0.012

                Component.onCompleted: {
                    if (selected) {
                        selectionPill.targetItem = this;
                    }
                }

                onSelectedChanged: {
                    if (selected) {
                        selectionPill.targetItem = this;
                    }
                }

                onHoveredChanged: {
                    if (hovered) {
                        generalList.currentIndex = rowWrap.index;
                    }
                }
                Accessible.role: Accessible.Button
                Accessible.name: rowWrap.modelData.label
                Accessible.onPressAction: root.activate(rowWrap.modelData)
                MouseArea {
                    id: rowInput
                    objectName: "general-row-input-" + rowWrap.index
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => root.activate(rowWrap.modelData)
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.pad * 1.5
                    anchors.right: mark.left
                    anchors.rightMargin: Theme.gap
                    anchors.verticalCenter: parent.verticalCenter
                    textFormat: Text.PlainText
                    text: (rowWrap.modelData.icon ? rowWrap.modelData.icon + "  " : "") + rowWrap.modelData.label
                    color: row.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 1
                    font.weight: (row.selected || row.focused) ? Font.Medium : Font.Normal
                    elide: Text.ElideRight
                }
                Text {
                    id: mark
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.pad * 1.5
                    anchors.verticalCenter: parent.verticalCenter
                    text: rowWrap.modelData.endMark || ""
                    textFormat: Text.PlainText
                    color: row.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }
            }
        }
    }
}
