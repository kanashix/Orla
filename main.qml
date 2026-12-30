import QtQuick
import org.kde.ki18n as Ki
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as Core

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: Core.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: "Orla"
    toolTipSubText: board.unread ? board.unreadText : Ki.KI18n.i18nd("orla", "Desktop controls")
    Plasmoid.onActivated: popup.activateByKey()
    function toggle() { popup.toggle() }
    fullRepresentation: MouseArea {
        id: trigger
        OrlaTip {
            mainText: root.toolTipMainText
            subText: root.toolTipSubText
            location: Plasmoid.location
            active: !popup.visible
        }
        readonly property int panelHeight: 36
        implicitWidth: Plasmoid.formFactor === Core.Types.Horizontal
            ? logo.implicitWidth + 2 * board.md : panelHeight
        implicitHeight: panelHeight
        Layout.minimumWidth: implicitWidth; Layout.minimumHeight: implicitHeight
        Layout.preferredWidth: implicitWidth; Layout.preferredHeight: implicitHeight
        Layout.maximumWidth: implicitWidth; Layout.maximumHeight: implicitHeight
        Layout.alignment: Qt.AlignCenter
        hoverEnabled: true
        activeFocusOnTab: true
        Accessible.name: Ki.KI18n.i18nd("orla", "Orla, control panel")
        Accessible.expandable: true
        Accessible.description: (board.unread ? board.unreadText + ". " : "") + Ki.KI18n.i18nd("orla", "Press Enter or Space to open. Use the arrow keys to switch widgets.")
        Accessible.expanded: popup.visible
        Accessible.role: Accessible.Button
        Accessible.onPressAction: popup.activateByKey()
        Keys.onPressed: event => popup.panelKey(event)
        onClicked: root.toggle()
        ButtonMotion {
            surface: disc; label: logo; duration: board.quick
            hovered: trigger.containsMouse; down: trigger.pressed
        }
        OrlaSurface {
            id: disc
            tones: board.tones
            anchors.centerIn: parent
            width: Math.min(trigger.implicitWidth, parent.width)
            height: Math.min(trigger.panelHeight, parent.height)
            radius: board.cornerRadius
            color: board.tones.panelAction(popup.visible, trigger.containsMouse || trigger.pressed)
            keyboardFocus: trigger.activeFocus
            Behavior on color { ColorAnimation { duration: board.quick; easing.type: Easing.OutCubic } }
        }
        Glyph {
            id: logo
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: !counter.visible ? 0 : disc.width < 48 ? -4 : board.unread > 9 ? -8 : -4
            anchors.verticalCenterOffset: !counter.visible ? 0 : disc.width < 48 ? 8 : 4
            kind: "orla"
            ink: popup.visible ? board.inverse : board.ink
            Accessible.ignored: true
        }
        UnreadBadge {
            id: counter
            objectName: "panelBadge"
            height: disc.width < 48 ? 16 : 18
            unread: board.unread
            tones: board.tones; fonts: board.fonts
            anchors.right: disc.right; anchors.top: disc.top
        }
    }
    OrlaPopup {
        id: popup
        title: Ki.KI18n.i18nd("orla", "Orla · Control panel")
        visualParent: root.fullRepresentationItem
        location: Plasmoid.location
        backgroundHints: Core.Dialog.NoBackground
        motionDuration: board.duration
        themeBase: board.tones.base
        onRefreshBlur: board.blur(popup)
        body: board
        mainItem: Item {
            width: board.width + 2 * popup.shadowMargin
            height: board.height + 2 * popup.shadowMargin
            Board {
                x: popup.shadowMargin; y: popup.shadowMargin
                id: board
                width: implicitWidth; height: implicitHeight
                opened: popup.visible
                enabled: !popup.exiting
                opacity: popup.progress
                transformOrigin: Item.Top
                scale: 0.965 + 0.035 * popup.progress
                Keys.onEscapePressed: if (page) back(); else popup.closeByKey()
            }
            TapHandler {
                onTapped: point => {
                    if (!board.contains(board.mapFromItem(parent, point.position)))
                        popup.dismiss()
                }
            }
        }
    }
}
