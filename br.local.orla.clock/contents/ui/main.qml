import QtQuick
import org.kde.ki18n as Ki
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as Core
import org.kde.plasma.clock as Time
import org.kde.notification as Notify
import "style"
pragma ComponentBehavior: Bound
PlasmoidItem {
    id: applet
    readonly property bool vertical: Plasmoid.formFactor === Core.Types.Vertical
    readonly property bool panel: vertical || Plasmoid.formFactor === Core.Types.Horizontal
    readonly property string timeText: clock.dateTime.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
    readonly property string dateText: clock.dateTime.toLocaleDateString(Qt.locale(), Locale.LongFormat)
    Time.Clock {
        id: clock
        trackSeconds: popup.visible || (!applet.panel && applet.visible)
    }
    component Alert: Notify.Notification {
        componentName: "plasma_applet_timer"
        eventId: "timerFinished"
        iconName: "clock"
        flags: Notify.Notification.Persistent
        autoDelete: false
    }
    Alert { id: alarm; title: Ki.KI18n.i18nd("orla", "Orla · Alarm") }
    Alert { id: timer; title: Ki.KI18n.i18nd("orla", "Orla · Timer"); text: Ki.KI18n.i18nd("orla", "Time is up.") }
    TimeTools {
        id: timeTools
        settings: Plasmoid.configuration
        viewing: applet.panel ? popup.visible : applet.visible
        onAlarmDue: time => {
            alarm.text = Ki.KI18n.i18nd("orla", "Alarm for ") + time
            alarm.sendEvent()
        }
        onTimerDue: timer.sendEvent()
    }
    Plasmoid.backgroundHints: Core.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: panel ? trigger : card
    Plasmoid.onActivated: if (panel) popup.activateByKey()
    toolTipMainText: timeText
    toolTipSubText: dateText

    Component {
        id: trigger
        Controls.AbstractButton {
            id: button
            Keys.onPressed: event => popup.panelKey(event)
            OrlaTip {
                mainText: applet.toolTipMainText
                subText: applet.toolTipSubText
                location: Plasmoid.location
                active: !popup.visible
            }
            ButtonMotion { control: button; duration: Orla.quick }
            padding: 0
            Layout.preferredWidth: applet.vertical ? Orla.panelHeight : Orla.panelWidth(digits.implicitWidth)
            Layout.minimumWidth: Layout.preferredWidth
            Layout.maximumWidth: Layout.preferredWidth
            Layout.preferredHeight: applet.vertical ? 64 : Orla.panelHeight
            Layout.maximumHeight: Layout.preferredHeight
            Layout.alignment: Qt.AlignCenter
            Accessible.name: Ki.KI18n.i18nd("orla", "Clock, ") + applet.timeText
            Accessible.expandable: true
            Accessible.description: Ki.KI18n.i18nd("orla", "Press Enter or Space to open. Use the arrow keys to switch widgets.")
            Accessible.expanded: popup.visible
            onClicked: popup.toggle()
            background: OrlaSurface {
                radius: Orla.cornerRadius
                color: Orla.panelAction(popup.visible, button.hovered || button.down)
                Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
                keyboardFocus: button.visualFocus
            }
            contentItem: Text {
                id: digits
                text: applet.vertical ? applet.timeText.replace(/[:.\s\u202f]+/g, "\n") : applet.timeText
                font: Orla.fonts.panel
                fontSizeMode: Text.Fit
                minimumPixelSize: 10
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                color: popup.visible ? Orla.inverse : Orla.ink
            }
        }
    }
    OrlaPopup {
        id: popup
        title: Ki.KI18n.i18nd("orla", "Orla · Clock")
        motionDuration: Orla.duration
        themeBase: Orla.base
        backgroundHints: Orla.bridge.item ? Core.Dialog.NoBackground : Core.Dialog.StandardBackground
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
                width: 424; height: 456
                active: applet.panel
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
            Layout.minimumWidth: 344; Layout.minimumHeight: 424
            Layout.preferredWidth: 424; Layout.preferredHeight: 456
            Dashboard {
                id: view
                anchors.fill: parent
                anchors.margins: Orla.inset
                tools: timeTools
                now: clock.dateTime
                dateText: applet.dateText
            }
        }
    }
}
