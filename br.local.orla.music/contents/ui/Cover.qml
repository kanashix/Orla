import QtQuick
import org.kde.ki18n as Ki
import Qt5Compat.GraphicalEffects
import "style"

Item {
    id: cover
    property string url
    property bool playing

    OrlaSurface {
        id: frame
        outlined: true
        anchors.centerIn: parent
        width: Math.min(cover.width, cover.height)
        height: width
        radius: Orla.cornerRadius
        color: art.status === Image.Ready ? "transparent" : Orla.accent
        Bars {
            anchors.centerIn: parent
            playing: cover.playing
            ink: Orla.inverse
            visible: art.status === Image.Null || art.status === Image.Error
        }
        OrlaNotice.Indicator {
            anchors.centerIn: parent
            visible: art.status === Image.Loading
            ink: Orla.inverse; animate: Orla.duration > 0
            Accessible.role: Accessible.StaticText
            Accessible.name: Ki.KI18n.i18nd("orla", "Loading cover art")
        }
        Image {
            id: art
            anchors.fill: parent
            source: cover.url
            sourceSize: Qt.size(512, 512)
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            visible: status === Image.Ready
            layer.enabled: visible
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: frame.width
                    height: frame.height
                    radius: frame.radius
                }
            }
            onStatusChanged: if (status === Image.Ready && Orla.duration > 0) reveal.restart()
            NumberAnimation {
                id: reveal
                target: art
                property: "opacity"
                from: 0
                to: 1
                duration: Orla.duration
                easing.type: Easing.OutCubic
            }
        }
    }
}
