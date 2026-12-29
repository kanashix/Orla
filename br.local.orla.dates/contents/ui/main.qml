pragma ComponentBehavior: Bound
import QtQuick
import "style"
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "Dates.js" as Dates

PlasmoidItem {
    id: applet
    readonly property bool panel: Plasmoid.formFactor===PlasmaCore.Types.Horizontal || Plasmoid.formFactor===PlasmaCore.Types.Vertical
    property date today: new Date()
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: {const d=new Date();if(Dates.serial(d)!==Dates.serial(applet.today))applet.today=d}
    }
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Plasmoid.onActivated: if(panel) popup.activateByKey()
    fullRepresentation: applet.panel ? trigger : card
    toolTipMainText: Dates.cap(today.toLocaleDateString(Qt.locale("pt_BR"),"dddd, d 'de' MMMM 'de' yyyy"))
    toolTipSubText: "Abrir calendário"
    Component { id: trigger; AbstractButton {
        id: key
        Keys.onPressed: event => popup.panelKey(event)
        OrlaTip {
            mainText: applet.toolTipMainText
            subText: applet.toolTipSubText
            location: Plasmoid.location
            active: !popup.visible
        }
        ButtonMotion { control: key; duration: Orla.quick }
        padding: 0
        Layout.preferredWidth: Plasmoid.formFactor === PlasmaCore.Types.Vertical ? Orla.panelHeight : Orla.panelWidth(dateLabel.implicitWidth)
        Layout.minimumWidth: Layout.preferredWidth
        Layout.maximumWidth: Layout.preferredWidth
        Layout.preferredHeight: Plasmoid.formFactor === PlasmaCore.Types.Vertical ? 64 : Orla.panelHeight
        Layout.maximumHeight: Layout.preferredHeight
        Layout.alignment: Qt.AlignCenter
        Accessible.name: "Calendário, " + applet.toolTipMainText
        Accessible.expandable: true
        Accessible.description: "Enter ou Espaço para abrir. Setas para mudar de widget."
        Accessible.expanded: popup.visible
        onClicked: popup.toggle()
        background: OrlaSurface { radius: Orla.cornerRadius; color: Orla.panelAction(popup.visible, key.hovered || key.down); Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } } keyboardFocus: key.visualFocus }
        contentItem: Text {
            id: dateLabel
            text: Dates.shortDate(applet.today).replace(" ", Plasmoid.formFactor === PlasmaCore.Types.Vertical ? "\n" : " ")
            font: Orla.fonts.panel
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            color: popup.visible ? Orla.inverse : Orla.ink
        }
    }
    }
    OrlaPopup {
        id: popup
        title: "Orla · Calendário"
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
                width: 480; height: 520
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
    Component { id: card; Glass {
            property alias sectionBar: view.sectionBar
        Layout.minimumWidth: 368; Layout.minimumHeight: 432
        Layout.preferredWidth: applet.panel ? 480 : 416
        Layout.preferredHeight: applet.panel ? 520 : 448
        CalendarView { id: view; anchors.fill: parent; anchors.margins: Orla.inset; today: applet.today }
    }
}
}
