import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami

OrlaSurface {
    id: notice
    enum Kind { Info, Warning, Error, Success, Empty, Loading }
    readonly property bool placeholder: kind === OrlaNotice.Empty || kind === OrlaNotice.Loading
    property bool animate: true
    property int kind: OrlaNotice.Info
    required property var fonts
    property alias title: heading.text
    property alias detail: body.text
    radius: 16
    color: tones.tile
    implicitHeight: Math.max(placeholder ? 24 : 0, content.height) + 32
    Accessible.role: kind === OrlaNotice.Info || placeholder ? Accessible.StaticText : Accessible.AlertMessage
    property bool announceChanges: true
    readonly property string message: [title, detail].filter(Boolean).join(" ")
    Accessible.name: message
    Accessible.focusable: false
    onMessageChanged: speech.restart()
    onVisibleChanged: if (visible) speech.restart(); else speech.stop()
    Timer {
        id: speech
        interval: notice.kind === OrlaNotice.Loading ? 700 : 200
        onTriggered: {
            if (!notice.announceChanges || !notice.visible || !notice.Window.window?.active || !notice.message) return
            notice.Accessible.announce(notice.message, notice.kind === OrlaNotice.Error
                ? Accessible.Assertive : Accessible.Polite)
        }
    }

    component Indicator: Shape {
        id: icon
        required property color ink
        required property bool animate
        property bool busy: true
        width: 24; height: 24
        ShapePath {
            strokeWidth: 2; strokeColor: icon.ink; fillColor: "transparent"
            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: icon.busy ? "M12 3 A9 9 0 1 1 3 12"
                      : "M3 12 L6 5 H18 L21 12 V19 H3 Z M3 12 H8 L10 15 H14 L16 12 H21"
            }
        }
        rotation: spin.running ? angle : 0
        property real angle: 0
        NumberAnimation on angle {
            id: spin
            running: icon.busy && icon.animate && icon.visible && icon.Window.window?.visible === true
            from: 0; to: 360; duration: 900; loops: Animation.Infinite
        }
    }
    Indicator {
        x: 16; anchors.verticalCenter: parent.verticalCenter
        visible: notice.placeholder; ink: notice.tones.secondary
        busy: notice.kind === OrlaNotice.Loading; animate: notice.animate
    }
    Rectangle {
        visible: !notice.placeholder
        x: 16; y: 16; width: 4; radius: 2; height: content.height
        color: notice.kind === OrlaNotice.Error ? Kirigami.Theme.negativeTextColor
             : notice.kind === OrlaNotice.Warning ? Kirigami.Theme.neutralTextColor
             : notice.kind === OrlaNotice.Success ? Kirigami.Theme.positiveTextColor : notice.tones.focus
    }
    Column {
        id: content
        x: notice.placeholder ? 56 : 32; anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - 16; spacing: 4
        Text {
            id: heading
            width: parent.width; font: notice.fonts.label; color: notice.tones.ink
            textFormat: Text.PlainText; wrapMode: Text.Wrap
        }
        Text {
            id: body
            visible: !!text; width: parent.width
            font: notice.fonts.body; color: notice.tones.secondary
            textFormat: Text.PlainText; wrapMode: Text.Wrap
        }
    }
}
