pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris

PlasmoidItem {
    id: applet
    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal || Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property var player: mprisModel.activePlayer
    readonly property string song: [player?.artist,player?.track].filter(Boolean).join(" - ") || Ki.KI18n.i18nd("orla", "No Media")
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    readonly property bool panelMode: inPanel
    Plasmoid.onActivated: if (panelMode) popup.activateByKey()
    toolTipMainText: song
    toolTipSubText: player?.identity || Ki.KI18n.i18nd("orla", "Open player")
    toolTipTextFormat: Text.PlainText
    Sources { id: mprisModel }
    fullRepresentation: applet.panelMode ? trigger : card
    Component {
        id: trigger
        Item {
            id: musicButton
            Binding { target: popup; property: "trigger"; value: click }
            readonly property int labelInset: bars.implicitWidth + Orla.panelGap + 2*Orla.panelPadding
            Layout.minimumWidth: Orla.panelHeight
            Layout.preferredHeight: Orla.panelHeight
            Layout.maximumHeight: Orla.panelHeight
            Layout.alignment: Qt.AlignCenter
            // Plasma can allocate a few pixels less than the preferred width.
            Layout.preferredWidth: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
                ? Math.min(256, Math.ceil(caption.implicitWidth) + labelInset + Orla.lineGap) : Orla.panelHeight
            Layout.maximumWidth: Layout.preferredWidth
            OrlaSurface {
                id: musicTile
                anchors.centerIn: parent
                width: parent.width
                height: Math.min(parent.height,Orla.panelHeight)
                radius: Orla.cornerRadius
                color: Orla.panelAction(popup.visible, click.hovered || click.down)
                Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
                keyboardFocus: click.visualFocus
                Row {
                    anchors.centerIn: parent
                    spacing: Orla.panelGap
                    Bars { id: bars; ink: popup.visible ? Orla.inverse : Orla.ink; playing: applet.player?.playbackStatus === Mpris.PlaybackStatus.Playing; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        id: caption
                        visible: musicButton.width >= musicButton.labelInset + 16
                        width: Math.max(0,musicButton.width-musicButton.labelInset)
                        text: applet.song
                        elide: width >= Math.floor(implicitWidth) ? Text.ElideNone : Text.ElideRight
                        font: Orla.fonts.panel
                        color: popup.visible ? Orla.inverse : Orla.ink; textFormat: Text.PlainText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
            AbstractButton {
                id: click
                Keys.onPressed: event => popup.panelKey(event)
                OrlaTip {
                    mainText: applet.toolTipMainText
                    subText: applet.toolTipSubText
                    location: Plasmoid.location
                    active: !popup.visible
                }
                ButtonMotion { control: click; duration: Orla.quick; surface: musicTile }
                anchors.fill: parent
                hoverEnabled: true
                Accessible.name: applet.player ? Ki.KI18n.i18nd("orla", "Music, ") + applet.song : Ki.KI18n.i18nd("orla", "Music, nothing playing")
                Accessible.expandable: true
                Accessible.description: Ki.KI18n.i18nd("orla", "Press Enter or Space to open. Use the arrow keys to switch widgets.")
                Accessible.expanded: popup.visible
                onClicked: popup.toggle()
            }
        }
    }
    OrlaPopup {
        id: popup
        title: Ki.KI18n.i18nd("orla", "Orla · Music")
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
                width: 504; height: 440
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
            Layout.minimumWidth: 384
            Layout.minimumHeight: 376
            Layout.preferredWidth: 504
            Layout.preferredHeight: 440
            Deck { id: view; anchors.fill: parent; anchors.margins: Orla.inset; sources: mprisModel }
        }
    }
}
