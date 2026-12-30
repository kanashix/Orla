pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Controls
import org.kde.plasma.private.volume as Volume

Item {
    id: root
    implicitWidth: 368
    implicitHeight: 284
    required property var outputs

    Volume.SinkInputModel { id: streams }
    Volume.PulseObjectFilterModel {
        id: visibleStreams
        sourceModel: streams
        filters: [{ role: "VirtualStream", value: false }]
    }
    AudioMemory {
        id: memory
        streams: visibleStreams
        outputs: root.outputs
    }

    component VolumeRow: Item {
        id: row
        function reveal() {
            if (streamIndex >= 0) list.positionViewAtIndex(streamIndex, ListView.Contain)
            else list.positionViewAtBeginning()
        }
        property int streamIndex: -1
        required property string label
        property var audioObject: null
        property bool isMain: false
        implicitHeight: panel.implicitHeight + (routes.visible ? routes.height + Orla.gap : 0)
            + (error.visible ? error.height + Orla.gap : 0)
        readonly property real ratio: audioObject ? audioObject.volume / Volume.PulseAudio.NormalVolume : 0

        OrlaListRow {
            id: panel
            viewport: list
            width: parent.width
            highlighted: (slider.enabled && (slider.hovered || slider.pressed)) || (muteButton.enabled && muteButton.hovered)
            keyboardFocus: slider.enabled && slider.visualFocus
            OrlaMeter {
                control: slider
                x: slider.leftPadding; width: slider.availableWidth
                anchors.bottom: parent.bottom; anchors.bottomMargin: Orla.gap
                opacity: slider.enabled && !row.audioObject?.muted ? 1 : Orla.disabledOpacity
            }
        }

        Slider {
            id: slider
            objectName: "OrlaPercent"
            onVisualFocusChanged: if (visualFocus) row.reveal()
            Accessible.onIncreaseAction: if (enabled && visible && value < to) { increase(); moved() }
            Accessible.onDecreaseAction: if (enabled && visible && value > from) { decrease(); moved() }
            OrlaTip { mainText: slider.Accessible.name; subText: Math.round(slider.value) + "%" }
            anchors.fill: panel
            horizontalPadding: Orla.inset
            hoverEnabled: true
            from: 0
            to: Math.max(100, row.ratio * 100)
            value: row.ratio * 100
            stepSize: 1
            enabled: !!row.audioObject && row.audioObject.volumeWritable
            Accessible.name: row.isMain ? Ki.KI18n.i18nd("orla", "Master volume") : Ki.KI18n.i18nd("orla", "Volume of ") + row.label
            Accessible.description: !row.audioObject ? Ki.KI18n.i18nd("orla", "Unavailable") : row.audioObject.muted ? Ki.KI18n.i18nd("orla", "Muted") : Ki.KI18n.i18nd("orla", "Percentage")
            background: Item {}
            handle: null
            onMoved: {
                if (!enabled || !row.audioObject) return
                const level = Math.round(value * Volume.PulseAudio.NormalVolume / 100)
                row.audioObject.volume = level
                if (!row.isMain) memory.rememberVolume(row.audioObject, level)
            }
        }

        Row {
            anchors.fill: panel
            anchors.bottomMargin: Orla.inset
            anchors.leftMargin: Orla.gap
            anchors.rightMargin: 16
            spacing: Orla.gap

            Button {
                id: muteButton
                onVisualFocusChanged: if (visualFocus) row.reveal()
                OrlaTip { mainText: muteButton.text }
                ButtonMotion { control: muteButton; duration: Orla.quick }
                padding: 8
                implicitWidth: 40; implicitHeight: 40
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                height: 40
                enabled: !!row.audioObject
                opacity: enabled ? 1 : Orla.disabledOpacity
                readonly property bool muted: !!row.audioObject?.muted
                Accessible.checkable: true
                Accessible.checked: muted
                text: row.audioObject?.muted ? Ki.KI18n.i18nd("orla", "Unmute ") + row.label : Ki.KI18n.i18nd("orla", "Mute ") + row.label
                Accessible.name: text
                background: OrlaSurface {
                    radius: Orla.cornerRadius
                    readonly property bool highlighted: muteButton.enabled && (muteButton.hovered || muteButton.down)
                    color: muteButton.muted || highlighted ? Orla.action(muteButton.muted, highlighted) : "transparent"
                    Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
                    keyboardFocus: muteButton.visualFocus
                }
                contentItem: Item {
                    Glyph {
                        anchors.centerIn: parent
                        kind: row.audioObject?.muted ? "muted" : row.isMain ? "volume" : "grid"
                        ink: muteButton.muted ? Orla.inverse : Orla.ink
                    }
                }
                onClicked: {
                    if (!row.audioObject) return
                    const nextMuted = !row.audioObject.muted
                    row.audioObject.muted = nextMuted
                    if (!row.isMain) memory.rememberMute(row.audioObject, nextMuted)
                }
            }
            Text {
                id: labelText
                opacity: slider.enabled ? 1 : Orla.disabledOpacity
                width: Math.max(0, parent.width - muteButton.width - percent.width - parent.spacing * 2)
                anchors.verticalCenter: parent.verticalCenter
                text: row.label
                textFormat: Text.PlainText
                color: Orla.ink
                font: Orla.fonts.label
                elide: Text.ElideRight
            }
            Text {
                id: percent
                opacity: slider.enabled ? 1 : Orla.disabledOpacity
                anchors.verticalCenter: parent.verticalCenter
                text: row.audioObject ? (row.audioObject.muted && !slider.pressed ? Ki.KI18n.i18nd("orla", "Muted") : Math.round(slider.value) + "%") : "—"
                color: Orla.ink
                font: Orla.fonts.label
            }
        }

        StreamOutputs {
            id: routes
            anchors.top: panel.bottom
            anchors.topMargin: Orla.gap
            width: parent.width
            visible: !row.isMain
            outputs: row.isMain ? null : root.outputs
            stream: row.isMain ? null : row.audioObject
            application: row.label
            onConfirmed: name => memory.remember(row.audioObject, name)
            onReveal: row.reveal()
        }
        OrlaNotice {
            id: error
            anchors.top: routes.bottom
            anchors.topMargin: Orla.gap
            width: parent.width
            visible: routes.failed
            fonts: Orla.fonts
            kind: OrlaNotice.Error
            title: Ki.KI18n.i18nd("orla", "Could not switch audio output")
        }
    }

    ListView {
        id: list
        readonly property real rowWidth: width - scrollBar.gutter
        anchors.fill: parent
        spacing: Orla.inset
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: visibleStreams
        ScrollBar.vertical: OrlaScrollBar { id: scrollBar }
        header: Item {
            width: list.rowWidth
            height: primary.height + Orla.inset
            VolumeRow {
                id: primary
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                label: root.outputs.label(Volume.Server.defaultSink) || Ki.KI18n.i18nd("orla", "Master volume")
                isMain: true
                audioObject: Volume.Server.defaultSink
            }
        }
        delegate: VolumeRow {
            required property int index
            streamIndex: index
            required property var model
            width: list.rowWidth
            label: model.Client?.name && model.Client.name !== "pipewire-media-session" ? model.Client.name : model.Name || Ki.KI18n.i18nd("orla", "Application")
            audioObject: model.PulseObject
        }
        footer: OrlaNotice {
            width: list.rowWidth
            height: visible ? implicitHeight : 0
            visible: list.count === 0
            fonts: Orla.fonts
            kind: OrlaNotice.Empty
            title: Ki.KI18n.i18nd("orla", "No apps are playing audio")
        }
    }
}
