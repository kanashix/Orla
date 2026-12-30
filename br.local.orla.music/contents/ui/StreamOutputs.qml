pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import org.kde.ki18n as Ki
import "style"

Flow {
    id: routes
    required property var outputs
    required property var stream
    required property string application
    signal reveal()
    signal confirmed(string name)
    readonly property bool failed: failure.running
    spacing: Orla.gap
    Accessible.role: Accessible.Grouping
    Accessible.name: application + " · " + Ki.KI18n.i18nd("orla", "Audio output")

    Timer {
        id: confirmation
        property real requested: -1
        property string outputName
        interval: 2000
        onTriggered: if (routes.stream && routes.stream.deviceIndex !== requested) failure.restart()
    }
    Timer { id: failure; interval: 3500 }
    Connections {
        target: routes.stream
        function onDeviceIndexChanged() {
            if (routes.stream?.deviceIndex === confirmation.requested) {
                if (confirmation.running) routes.confirmed(confirmation.outputName)
                confirmation.stop()
                failure.stop()
            }
        }
    }
    Repeater {
        id: buttons
        model: routes.outputs
        delegate: Button {
            id: choice
            required property var model
            readonly property var sink: model.PulseObject
            readonly property bool selected: !!sink && routes.stream?.deviceIndex === sink.index
            readonly property bool pending: confirmation.running && confirmation.requested === sink?.index && !selected
            width: buttons.count === 1 ? routes.width : (routes.width - routes.spacing) / 2
            height: 40
            horizontalPadding: Orla.gap
            text: routes.outputs.label(sink)
            enabled: !!routes.stream && !!sink
            Accessible.role: Accessible.RadioButton
            Accessible.name: routes.application + " · " + text
            Accessible.description: pending ? Ki.KI18n.i18nd("orla", "Switching…") : ""
            Accessible.checkable: true
            Accessible.checked: selected
            checked: selected
            onVisualFocusChanged: if (visualFocus) routes.reveal()
            OrlaTip { mainText: choice.text; subText: choice.sink?.description || "" }
            ButtonMotion { control: choice; duration: Orla.quick }
            contentItem: Text {
                text: choice.pending ? choice.Accessible.description : choice.text
                textFormat: Text.PlainText
                font: Orla.fonts.label
                color: choice.selected ? Orla.inverse : Orla.ink
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: OrlaListRow {
                chosen: choice.selected
                keyboardFocus: choice.visualFocus
                highlighted: choice.hovered || choice.down
            }
            onClicked: {
                failure.stop()
                if (selected && !confirmation.running) {
                    routes.confirmed(sink.name)
                    return
                }
                confirmation.requested = sink.index
                confirmation.outputName = sink.name
                confirmation.restart()
                routes.stream.deviceIndex = sink.index
            }
        }
    }
    Text {
        visible: buttons.count === 0
        width: routes.width
        font: Orla.fonts.caption
        color: Orla.secondary
        text: Ki.KI18n.i18nd("orla", "No audio outputs available")
    }
}
