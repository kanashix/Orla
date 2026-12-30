import QtQuick

Rectangle {
    id: badge
    required property int unread
    required property SurfacePalette tones
    required property Typography fonts
    visible: unread > 0
    implicitHeight: 18
    implicitWidth: Math.max(height, Math.ceil(number.implicitWidth) + 8)
    radius: height / 2
    color: tones.palette.highlight
    border.color: tones.base
    border.width: 1
    Accessible.ignored: true
    Text {
        id: number
        anchors.centerIn: parent
        text: badge.unread > 99 ? "99+" : String(badge.unread)
        font.family: badge.fonts.family
        font.pixelSize: 11
        font.weight: Font.Bold
        color: badge.tones.palette.highlightedText
        Accessible.ignored: true
    }
}
