pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: applet
    readonly property bool horizontal: Plasmoid.formFactor===PlasmaCore.Types.Horizontal
    readonly property bool vertical: Plasmoid.formFactor===PlasmaCore.Types.Vertical
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    readonly property bool panelMode: horizontal || vertical
    Plasmoid.onActivated: if (panelMode) popup.activateByKey()
    Readings { id: sensors }
    toolTipMainText: "CPU "+sensors.percent(sensors.cpu)+" · RAM "+sensors.percent(sensors.ram)+Ki.KI18n.i18nd("orla", " · Disk ")+sensors.percent(sensors.disk)
    toolTipSubText: Ki.KI18n.i18nd("orla", "Open system monitor")
    fullRepresentation: applet.panelMode ? trigger : card
    Component {
        id: trigger
        AbstractButton {
            id: toggle
            Keys.onPressed: event => popup.panelKey(event)
            OrlaTip {
                mainText: applet.toolTipMainText
                subText: applet.toolTipSubText
                location: Plasmoid.location
                active: !popup.visible
            }
            ButtonMotion { control: toggle; duration: Orla.quick }
            padding: 0
            readonly property int diameter: Orla.panelHeight - Orla.panelGap
            readonly property int length: Orla.panelWidth(3*diameter + 2*Orla.panelGap)
            Layout.preferredWidth: applet.vertical ? Orla.panelHeight : length
            Layout.minimumWidth: Layout.preferredWidth
            Layout.maximumWidth: Layout.preferredWidth
            Layout.preferredHeight: applet.vertical ? length : Orla.panelHeight
            Layout.maximumHeight: Layout.preferredHeight
            Layout.alignment: Qt.AlignCenter
            Accessible.name: Ki.KI18n.i18nd("orla", "System monitor, ") + applet.toolTipMainText
            Accessible.expandable: true
            Accessible.description: Ki.KI18n.i18nd("orla", "Press Enter or Space to open. Use the arrow keys to switch widgets.")
            Accessible.expanded: popup.visible
            onClicked: popup.toggle()
            background: OrlaSurface {
                radius: Orla.cornerRadius
                color: Orla.panelAction(popup.visible, toggle.hovered || toggle.down)
                Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
                keyboardFocus: toggle.visualFocus
            }
            contentItem: Item {
                Grid {
                    anchors.centerIn: parent
                    columns: applet.vertical ? 1 : 3
                    spacing: Orla.panelGap
                    Repeater {
                        model: ["cpu","ram","disk"]
                        Ring {
                            required property string modelData
                            width: toggle.diameter; height: width
                            ink: popup.visible ? Orla.inverse : Orla.ink
                            kind: modelData
                            percent: sensors[modelData]
                        }
                    }
                }
            }
        }
    }
    OrlaPopup {
        id: popup
        title: Ki.KI18n.i18nd("orla", "Orla · System monitor")
        motionDuration: Orla.duration
        themeBase: Orla.base
        backgroundHints: Orla.bridge.item ? PlasmaCore.Dialog.NoBackground : PlasmaCore.Dialog.StandardBackground
        onPrepare: Orla.sync()
        onRefreshBlur: Orla.blur(popup)
        visualParent: applet.fullRepresentationItem
        location: Plasmoid.location
        body: cardLoader
        mainItem: Item {
            width: cardLoader.width + 2 * popup.shadowMargin
            height: cardLoader.height + 2 * popup.shadowMargin
            Loader {
                id: cardLoader
                x: popup.shadowMargin; y: popup.shadowMargin
                width: 496; height: 440
                active: applet.panelMode
                visible: popup.visible
                sourceComponent: card
                enabled: !popup.exiting
                opacity: popup.progress
                transformOrigin: Item.Top
                scale: 0.965 + 0.035 * popup.progress
                Keys.onEscapePressed: popup.closeByKey()
            }
            TapHandler {
                onTapped: point => {
                    if (!cardLoader.contains(cardLoader.mapFromItem(parent, point.position)))
                        popup.dismiss()
                }
            }
        }
    }
    Component {
        id: card
        Glass {
            property alias sectionBar: view.sectionBar
            Layout.minimumWidth: 400
            Layout.minimumHeight: 368
            Layout.preferredWidth: 496
            Layout.preferredHeight: 440
            Dashboard { id: view; anchors.fill: parent; anchors.margins: Orla.inset; readings: sensors }
        }
    }
}
