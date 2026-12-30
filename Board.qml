import QtQuick
import org.kde.ki18n as Ki
import QtQuick.Controls.Basic
import QtQuick.Effects
import org.kde.coreaddons as CoreAddons
import "engine4" as Backend

OrlaSurface {
    id: root
    tones: boardPalette
    panelSurface: true
    implicitWidth: 744; implicitHeight: 372; radius: panelRadius
    color: tones.glass
    Behavior on color { ColorAnimation { duration:root.duration; easing.type:Easing.OutCubic } }
    property bool opened: false
    readonly property int unread: notificationList.unread
    readonly property string unreadText: unread === 1 ? Ki.KI18n.i18nd("orla", "1 unread notification")
        : Ki.KI18n.i18nd("orla", "%1 unread notifications", unread)
    property alias sectionBar: railButtons
    Keys.onPressed: event => railButtons.handle(event)
    property string page: ""
    property string confirm: ""
    property string mouseId: ""
    property var devices: p.mice || []
    readonly property int mouseIndex: Math.max(0, devices.findIndex(device => device.id === mouseId))
    readonly property var p: prefs.data
    readonly property var mouse: devices[mouseIndex] || ({})
    readonly property var titles: ({"audio":Ki.KI18n.i18nd("orla", "Audio"),"mouse":Ki.KI18n.i18nd("orla", "Mouse"),"keyboard":Ki.KI18n.i18nd("orla", "Keyboard"),"notifications":Ki.KI18n.i18nd("orla", "Notifications"),"desktops":Ki.KI18n.i18nd("orla", "Desktops"),"monitor":Ki.KI18n.i18nd("orla", "System monitor"),"network":networkName,"displays":Ki.KI18n.i18nd("orla", "Displays"),"dark":Ki.KI18n.i18nd("orla", "Dark mode"),"night":Ki.KI18n.i18nd("orla", "Night light"),"awake":Ki.KI18n.i18nd("orla", "Keep awake"),"mic":Ki.KI18n.i18nd("orla", "Microphone"),"settings":Ki.KI18n.i18nd("orla", "Orla appearance"),"power":Ki.KI18n.i18nd("orla", "Power"),"lock":Ki.KI18n.i18nd("orla", "Lock session")})
    Backend.Preferences { id:prefs; onError: msg=>root.message(msg) }
    Backend.DesktopControls { id: controls }
    CoreAddons.KUser { id: account }
    readonly property string userName: account.fullName.trim() || account.loginName || Ki.KI18n.i18nd("orla", "User")
    readonly property string networkName: s.networkType === "wifi" ? "Wi-Fi" :
        s.networkType === "ethernet" ? "Ethernet" : s.networkType ? Ki.KI18n.i18nd("orla", "Mobile network") : Ki.KI18n.i18nd("orla", "Network")
    property var screens: Qt.application.screens
    readonly property int screenCount: screens.length
    readonly property int quickCount: screenCount <= 2 ? screenCount : 0
    property string up: controls.uptime()
    onOpenedChanged: {
        controls.setActive(opened)
        if (opened) up=controls.uptime()
        else launch('')
    }
    Component.onCompleted: controls.setActive(opened)
    function blur(window) { controls.blur(window) }
    readonly property int listHeight: 56
    readonly property int panelRadius: 24
    readonly property int cornerRadius: 16
    readonly property int xs: 4
    readonly property int sm: 8
    readonly property int md: 16
    readonly property int lg: 24
    readonly property int xl: 32
    readonly property int xxl: 48
    readonly property int rail: 64
    SurfacePalette { id: boardPalette; data: root.s; tintOpacity: prefs.data.opacity / 100 }
    readonly property bool dark: tones.dark
    readonly property color ink: tones.ink
    readonly property color inverse: tones.inverse
    readonly property color tile: tones.tile
    readonly property color well: tones.tile
    readonly property color hover: tones.hover
    readonly property string face: s.family || Qt.application.font.family
    readonly property Typography fonts: Typography {
        family: root.face
        points: root.s.pointSize || 10
    }
    readonly property int duration: Math.round(200*Math.sqrt(s.motion??1))
    readonly property int quick: Math.round(duration*0.6)
    readonly property var s: controls.state
    function monitorLabel(port, screens) {
        const model = screens.find(screen => screen.name === port)?.model?.trim()
        return model && model !== port ? port + " · " + model : port
    }
    Timer { interval: 60000; running: root.opened; repeat: true; onTriggered: root.up=controls.uptime() }
    function message(msg, success = false) {
        if (!success) firstRead.stop()
        notice.kind = success ? OrlaNotice.Success : OrlaNotice.Error
        notice.title = msg
        timeout.restart()
    }
    function settlePage() {
        transition.stop()
        travel.x = 0
        content.opacity = 1
    }
    onDurationChanged: if (!duration && transition) settlePage()
    function launch(name) {
        notificationList.pending = null
        timeout.stop()
        if (name) firstRead.restart(); else firstRead.stop()
        const previous=page
        confirm=""
        page=name
        if (opened && previous!==page && duration>0) {
            transition.stop()
            offset.from=name?root.sm:-root.sm
            transition.restart()
        } else if (!opened || !duration) settlePage()
        prefs.load(name)
        mouseMenu.visible = false
        mouseId = ""
        if (name && name !== "lock") backBtn.forceActiveFocus()
        else if (!name && opened) root.forceActiveFocus()
    }
    ParallelAnimation {
        id:transition
        NumberAnimation { id:offset; target:travel; property:"x"; to:0; duration:root.duration; easing.type:Easing.OutCubic }
        NumberAnimation { target:content; property:"opacity"; from:0.48; to:1; duration:root.duration; easing.type:Easing.OutCubic }
    }
    function back() {
        if (notificationList.confirming) {
            notificationList.pending = null
            if (clearButton.enabled) clearButton.forceActiveFocus(Qt.TabFocusReason)
            else backBtn.forceActiveFocus(Qt.TabFocusReason)
        } else if (mouseMenu.visible) mouseMenu.closeMenu()
        else if (confirm) {
            confirm = ""
            backBtn.forceActiveFocus(Qt.TabFocusReason)
        } else {
            launch("")
            railButtons.focusCurrent()
        }
    }
    Timer { interval:3000; repeat:true; running:root.opened && ["notifications","desktops","keyboard","mouse"].includes(root.page); onTriggered:prefs.load(root.page) }
    Connections { target: controls; function onError(message) { root.message(message) } }
    component LabelText: Text {
        textFormat: Text.PlainText
        font: root.fonts.body
        renderType:Text.NativeRendering
        color: root.ink; elide: Text.ElideRight; maximumLineCount: 1
    }
    component IconSlot: Item {
        property alias kind: glyph.kind
        property alias ink: glyph.ink
        implicitWidth: 32; implicitHeight: 32
        Glyph { id: glyph; anchors.centerIn: parent }
    }
    component Action: AbstractButton {
        id: button
        OrlaTip { mainText: button.hint }
        property string glyph
        property string hint: ""
        property bool selected: false
        property bool menuFocus: false
        property color surface: root.tile
        property color fg: selected ? root.inverse : root.ink
        width: 48; height: 48
        padding: 0
        ButtonMotion { control: button; duration: root.quick }
        opacity: enabled ? 1 : root.tones.disabledOpacity
        focusPolicy: Qt.StrongFocus
        hoverEnabled: true
        Accessible.name: hint
        background: OrlaSurface {
            tones: root.tones
            radius: root.cornerRadius
            readonly property bool highlighted: button.enabled && (button.hovered || button.down)
            color: button.selected || highlighted ? tones.action(button.selected, highlighted) : button.surface
            Behavior on color { ColorAnimation { duration:root.quick; easing.type:Easing.OutCubic } }
            keyboardFocus: button.visualFocus || button.menuFocus
        }
        contentItem: IconSlot {
            kind: button.glyph; ink: button.fg
            transform: Translate {
                x: button.glyph === "notifications" && root.unread > 9 ? -4 : 0
                y: -x
            }
        }
    }
    OrlaSurface {
        tones: root.tones
        x: md; y: md; width: rail; height: 340; radius: root.cornerRadius; color: root.well
        Column {
            anchors.centerIn: parent
            spacing: root.sm
            Accessible.role: Accessible.PageTabList
            Accessible.name: Ki.KI18n.i18nd("orla", "Control panel")
            Accessible.description: Ki.KI18n.i18nd("orla", "Ctrl+Tab to switch sections. Tab to reach controls.")
            OrlaSections {
                id: railButtons
                vertical: true
                current: model.findIndex(entry => entry[2] === root.page)
                model: [["volume",Ki.KI18n.i18nd("orla", "Audio"),"audio"],["mouse",Ki.KI18n.i18nd("orla", "Mouse"),"mouse"],
                        ["keyboard",Ki.KI18n.i18nd("orla", "Keyboard"),"keyboard"],["notifications",Ki.KI18n.i18nd("orla", "Notifications"),"notifications"],
                        ["grid",Ki.KI18n.i18nd("orla", "Desktops"),"desktops"],["cpu",Ki.KI18n.i18nd("orla", "System monitor"),"monitor"]]
                Action {
                    required property var modelData
                    readonly property bool bell: modelData[2] === "notifications"
                    glyph: modelData[0]; surface: "transparent"
                    hint: modelData[1] + (bell && root.unread ? " · " + root.unreadText : "")
                    Accessible.name: modelData[1]
                    Accessible.description: bell && root.unread ? root.unreadText : ""
                    UnreadBadge {
                        objectName: parent.bell ? "bellBadge" : ""
                        unread: parent.bell ? root.unread : 0
                        tones: root.tones; fonts: root.fonts
                        anchors.top: parent.top; anchors.right: parent.right
                        z: 2
                    }
                    required property int index
                    activeFocusOnTab: activeFocus || index === Math.max(0, railButtons.current)
                    selected:root.page===modelData[2]
                    Accessible.role: Accessible.PageTab
                    Accessible.onPressAction: if (enabled && visible) {
                        if (!Accessible.selected) click()
                        forceActiveFocus(Qt.TabFocusReason)
                    }
                    Accessible.selectable: true
                    Accessible.selected: selected
                    onClicked: root.launch(selected?'':modelData[2])
                }
            }
        }
    }
    Item {
        id:content
        anchors.fill:parent
        transform:Translate { id:travel }
    Column {
        visible: !root.page
        x: root.md*2+root.rail; y: root.md; width: 632; spacing: root.md
        Item {
            width: parent.width; height: 64
            Rectangle {
                visible: !notice.visible
                width: 64; height: 64; radius: 32; color: root.tile
                LabelText { anchors.centerIn: parent; text: userName.charAt(0).toUpperCase(); font: root.fonts.value; visible: avatar.status===Image.Null || avatar.status===Image.Error }
                OrlaNotice.Indicator {
                    anchors.centerIn: parent; visible: avatar.status === Image.Loading
                    ink: root.ink; animate: root.duration > 0
                    Accessible.role: Accessible.StaticText
                    Accessible.name: Ki.KI18n.i18nd("orla", "Loading profile picture")
                }
                Image {
                    id: avatar; anchors.fill: parent; source: account.faceIconUrl
                    fillMode: Image.PreserveAspectCrop
                    smooth:true; mipmap:true; cache:false
                    layer.textureSize:Qt.size(256,256); layer.smooth:true; layer.mipmap:true
                    layer.enabled: true
                    layer.effect: MultiEffect { maskEnabled: true; maskSource: circle }
                }
                Rectangle { id: circle; anchors.fill: parent; radius: 32; antialiasing:true; layer.textureSize:Qt.size(256,256); layer.enabled: true; visible: false }
            }
            Column {
                visible: !notice.visible
                x: root.rail+root.md; anchors.verticalCenter: parent.verticalCenter; spacing: root.xs
                LabelText { Accessible.role: Accessible.StaticText; Accessible.name: Ki.KI18n.i18nd("orla", "User ") + userName + ", " + root.up; text: userName; font: root.fonts.title; width: 300 }
                LabelText { text: root.up; font: root.fonts.caption; color:root.ink; opacity:0.87; width:300 }
            }
            Row {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: root.md
                Row {
                    spacing: root.sm
                    Action { glyph: "mix"; hint: Ki.KI18n.i18nd("orla", "Orla appearance"); onClicked: root.launch("settings") }
                    Action { objectName:"systemSettings"; glyph:"settings"; hint:Ki.KI18n.i18nd("orla", "System Settings"); onClicked:controls.systemSettings() }
                }
                Row {
                    spacing: root.sm
                    Action { glyph: "lock"; hint: Ki.KI18n.i18nd("orla", "Lock session"); onClicked: root.launch("lock") }
                    Action { glyph: "power"; hint: Ki.KI18n.i18nd("orla", "Power options"); onClicked: root.launch("power") }
                }
            }
        }
        Grid {
            columns: 3; spacing: root.md
            component Tile: Action {
                id: t
                property string title
                property string detail
                property string module
                width: 200; height: 84; hint: title+" · "+detail
                onClicked: root.launch(module)
                contentItem: Item {
                    IconSlot { x: root.md; anchors.verticalCenter: parent.verticalCenter; kind: t.glyph; ink: t.fg }
                    Column {
                        x: root.xxl+root.sm; width: parent.width-x-root.md
                        spacing:root.xs; anchors.verticalCenter: parent.verticalCenter
                        LabelText { width: parent.width; text: t.title; color: t.fg; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 12; font: root.fonts.label }
                        LabelText { width: parent.width; text: t.detail; color: t.fg; opacity: 0.88; font: root.fonts.caption }
                    }
                }
            }
            Tile { title:root.networkName; detail:s.network?Ki.KI18n.i18nd("orla", "Connected"):Ki.KI18n.i18nd("orla", "Disconnected"); selected:!!s.network; glyph:s.networkType==="wifi"?"wifi":"network"; module:"network" }
            Tile { title:root.screenCount===1?Ki.KI18n.i18nd("orla", "Display"):Ki.KI18n.i18nd("orla", "Displays"); detail:Ki.KI18n.i18nd("orla", "%1 in use", root.screenCount); glyph:"display"; module:"displays" }
            Tile { title:Ki.KI18n.i18nd("orla", "Dark mode"); detail:selected?Ki.KI18n.i18nd("orla", "On"):Ki.KI18n.i18nd("orla", "Off"); selected:!!s.dark; glyph:"dark"; module:"dark" }
            Tile { title:Ki.KI18n.i18nd("orla", "Night light"); detail:selected?Ki.KI18n.i18nd("orla", "Enabled"):Ki.KI18n.i18nd("orla", "Disabled"); selected:!!s.night; glyph:"night"; module:"night" }
            Tile { title:Ki.KI18n.i18nd("orla", "Keep awake"); detail:selected?Ki.KI18n.i18nd("orla", "On"):Ki.KI18n.i18nd("orla", "Off"); selected:!!s.awake; glyph:"awake"; module:"awake" }
            Tile { title:Ki.KI18n.i18nd("orla", "Microphone"); detail:!s.micAvailable?Ki.KI18n.i18nd("orla", "Unavailable"):s.micMuted?Ki.KI18n.i18nd("orla", "Muted"):Ki.KI18n.i18nd("orla", "Active"); selected:!!s.micAvailable && !s.micMuted; glyph:s.micMuted?"micOff":"mic"; module:"mic" }
        }
        Row {
            spacing:root.md
            Level {
                width: root.screenCount === 0 ? 632 : root.screenCount === 2 ? 200 : 308
                title:Ki.KI18n.i18nd("orla", "Sound"); key:"volume"; glyph:s.muted?"muted":"volume"
            }
            Repeater {
                model: root.quickCount
                Level {
                    required property int index
                    objectName: "OrlaPercent"
                    width: root.screenCount === 1 ? 308 : 200
                    connector: root.screens[index]?.name || ""
                    key: "brightness:" + connector
                    title: root.screenCount === 1 ? Ki.KI18n.i18nd("orla", "Brightness") : connector || Ki.KI18n.i18nd("orla", "Screen %1", index + 1)
                }
            }
            Action {
                visible: root.screenCount > 2
                width: 308; height: 60
                hint: Ki.KI18n.i18nd("orla", "Adjust brightness for %1 displays", root.screenCount)
                onClicked: root.launch("displays")
                contentItem: Row {
                    leftPadding: root.md; spacing: root.sm
                    IconSlot { anchors.verticalCenter: parent.verticalCenter; kind: "sun"; ink:root.ink }
                    LabelText { anchors.verticalCenter: parent.verticalCenter; text: Ki.KI18n.i18nd("orla", "Brightness · %1 displays", root.screenCount); font:root.fonts.label }
                }
            }
        }
    }
    component Level: Slider {
        id: level
        objectName: "OrlaPercent"
        Accessible.onIncreaseAction: if (enabled && visible && value < to) { increase(); moved() }
        Accessible.onDecreaseAction: if (enabled && visible && value > from) { decrease(); moved() }
        OrlaTip { mainText: level.controlName; subText: level.enabled ? Math.round(level.value) + "%" : Ki.KI18n.i18nd("orla", "Unavailable") }
        property string key
        property string connector: ""
        property string title: connector
        readonly property string displayLabel: connector ? root.monitorLabel(connector, root.screens) : ""
        readonly property string controlName: connector ? Ki.KI18n.i18nd("orla", "Brightness of %1", displayLabel) : title
        property string glyph:"sun"
        property int actual: key==="opacity"?p.opacity:key==="speed"?(root.mouse.speed??-1):(s[key]??-1)
        property string targetMouse: ""
        property int targetValue: 0
        width:200; height:60; padding:0; horizontalPadding:root.md; hoverEnabled:true; from:key==="opacity"?45:0; to:key==="opacity"?95:100; stepSize:1
        opacity: enabled ? 1 : root.tones.disabledOpacity
        enabled:actual>=0; wheelEnabled:false
        Accessible.name: controlName
        Accessible.description: enabled ? Ki.KI18n.i18nd("orla", "Percentage") : Ki.KI18n.i18nd("orla", "Unavailable")
        Binding on value { value:Math.max(level.from,level.actual); when: !level.pressed && ((!send.running && !hold.running) || (level.key === "speed" && level.targetMouse !== root.mouse.id)); restoreMode:Binding.RestoreNone }
        onKeyChanged: {
            send.stop()
            hold.stop()
        }
        onMoved: {
            targetMouse = root.mouse.id || ""
            targetValue = Math.round(value)
            send.restart()
        }
        Timer {
            id:send; interval:level.key.startsWith("brightness:") || level.key==="speed"?250:100
            onTriggered: {
                hold.restart()
                if (level.key === "speed") {
                    const index = root.devices.findIndex(device => device.id === level.targetMouse)
                    if (index >= 0) prefs.apply("speed", index, level.targetValue)
                } else if (level.key === "opacity") prefs.apply("opacity", 0, Math.round(level.value))
                else controls.act(level.key,Math.round(level.value))
            }
        }
        Timer { id:hold; interval:700 }
        handle: null
        background: OrlaSurface {
            tones: root.tones
            radius: root.cornerRadius; color: root.tile
            keyboardFocus: level.visualFocus
            Item {
                width: parent.width; height: parent.height - root.md
                IconSlot { x: root.md; anchors.verticalCenter: parent.verticalCenter; kind: level.glyph; ink: root.ink }
                LabelText {
                    x: root.xxl + root.sm
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, amount.x - x - root.sm)
                    text: level.title; font: root.fonts.label
                }
                LabelText {
                    id: amount
                    anchors.right: parent.right; anchors.rightMargin: root.md
                    anchors.verticalCenter: parent.verticalCenter
                    text: level.enabled ? Math.round(level.value) + "%" : "—"
                    font: root.fonts.label
                }
            }
            OrlaMeter {
                tones: root.tones; duration: root.quick; control: level; opacity: 1
                x: level.leftPadding; width: level.availableWidth
                anchors.bottom: parent.bottom; anchors.bottomMargin: root.sm
            }
        }
    }
    component Option: Action {
        id:option
        property bool toggleMode: false
        property bool choiceMode: false
        Accessible.role: toggleMode ? Accessible.Switch : choiceMode ? Accessible.RadioButton : Accessible.Button
        Accessible.checkable: toggleMode || choiceMode
        checked: (toggleMode || choiceMode) && selected
        Accessible.checked: checked
        Accessible.name: toggleMode || choiceMode ? label : hint
        property string label
        property string detail
        width:600; height:root.listHeight
        hint:label+(detail?" · "+detail:"")
        contentItem:Item {
            LabelText { x:root.md; width:Math.max(0, parent.width-end.implicitWidth-root.xl-root.sm); anchors.verticalCenter:parent.verticalCenter; text:option.label; font: root.fonts.label; color:option.fg }
            Row {
                id: end
                anchors.right: parent.right; anchors.rightMargin: root.md
                anchors.verticalCenter: parent.verticalCenter; spacing: root.sm
                LabelText { visible: !!text; anchors.verticalCenter: parent.verticalCenter; text: option.detail; color: option.selected ? option.fg : root.tones.secondary; font: root.fonts.caption }
                OrlaCheck {
                    visible: option.choiceMode
                    anchors.verticalCenter: parent.verticalCenter
                    chosen: option.selected
                    ink: root.ink; inverse: root.inverse; duration: root.quick
                }
                OrlaSwitch {
                    visible: option.toggleMode
                    anchors.verticalCenter: parent.verticalCenter
                    active: option.selected; tones: root.tones; duration: root.quick
                }
                Glyph {
                    visible: !!kind; anchors.verticalCenter: parent.verticalCenter
                    kind: option.glyph; ink: option.fg
                    rotation: option === mouseSelector ? (mouseMenu.visible ? -90 : 90) : 0
                    Behavior on rotation { NumberAnimation { duration: root.quick; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
    component Decision: Action {
        id: decision
        width: 296; height: root.listHeight
        contentItem: LabelText {
            text: decision.hint; font: root.fonts.label; color: decision.fg
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
    }
    Timer { id: firstRead; interval: 5000 }
    component DataState: OrlaNotice {
        property string waiting
        announceChanges: !timeout.running
        property string empty
        property bool unresolved: true
        width: 600; tones: root.tones; fonts: root.fonts; animate: root.duration > 0
        kind: unresolved && firstRead.running ? OrlaNotice.Loading : OrlaNotice.Empty
        title: kind === OrlaNotice.Loading ? waiting : empty
    }
    component Info: LabelText { Accessible.role: Accessible.StaticText; Accessible.name: text; width:600; height:32; verticalAlignment:Text.AlignVCenter }
    Item {
        visible:!!root.page
        x:root.rail+2*root.md; y:root.md; width:632; height:340
        Action { id:backBtn; glyph:"back"; hint:Ki.KI18n.i18nd("orla", "Back"); onClicked:root.back() }
        Decision {
            id: clearButton
            objectName: "clearNotifications"
            visible: root.page === "notifications" && !notificationList.confirming && !notice.visible
            enabled: notificationList.count > 0
            anchors.right: parent.right; anchors.rightMargin: root.md
            width: Math.max(144, contentItem.implicitWidth + root.xl); height: root.xxl
            hint: Ki.KI18n.i18nd("orla", "Clear all")
            onClicked: notificationList.requestClear()
        }
        LabelText { Accessible.role: Accessible.Heading; Accessible.name: text; visible: !notice.visible; x:root.rail; height:48; verticalAlignment:Text.AlignVCenter; text:root.titles[root.page]||""; font: root.fonts.title }
        Item {
            y: root.rail; width: parent.width; height: 276
            Flickable {
                id:scroll
                anchors.fill:parent; anchors.margins:root.md
                Connections {
                    target: scroll.Window.window
                    function onActiveFocusItemChanged() {
                        const item = scroll.Window.window?.activeFocusItem
                        if (!item || !scroll.visible || !item.activeFocus || mouseMenu.visible) return
                        let node = item
                        while (node && node !== body) node = node.parent
                        if (!node) return
                        const y = item.mapToItem(body, 0, 0).y
                        if (y < scroll.contentY) scroll.contentY = y
                        else if (y + item.height > scroll.contentY + scroll.height)
                            scroll.contentY = y + item.height - scroll.height
                    }
                }
                contentHeight:body.height; clip:true; boundsBehavior:Flickable.StopAtBounds
                interactive: body.view !== "notifications"
                ScrollBar.vertical: OrlaScrollBar {
                    parent: scroll.parent
                    anchors.left: scroll.right
                    anchors.top: scroll.top
                    anchors.bottom: scroll.bottom
                    ink: root.ink
                    duration: root.quick
                }
                Connections { target:root; function onPageChanged(){ scroll.contentY=0 } }
                Column {
                    id:body
                    width:600; spacing:root.md
                    readonly property string view:root.page
                    Column {
                        visible:body.view==="audio" || body.view==="mic"; spacing:root.sm
                        Level { width:600; title:Ki.KI18n.i18nd("orla", "Output volume"); key:"volume"; glyph:"volume" }
                        Row {
                            spacing:root.md
                            Option { width:292; toggleMode:true; label:Ki.KI18n.i18nd("orla", "Sound"); selected:enabled && !s.muted; enabled:s.volume>=0; onClicked:controls.act("mute",0) }
                            Option { width:292; toggleMode:true; label:Ki.KI18n.i18nd("orla", "Microphone"); selected:enabled && !s.micMuted; enabled:!!s.micAvailable; onClicked:controls.act("mic",0) }
                        }
                        Level { width:600; title:Ki.KI18n.i18nd("orla", "Microphone volume"); key:"micVolume"; glyph:"mic" }
                    }
                    Column {
                        visible:body.view==="displays"; spacing:root.md
                        Repeater {
                            id: displayList
                            objectName: "displayList"
                            model: root.screenCount
                            Level {
                                required property int index
                                width: 600
                                connector: root.screens[index]?.name || ""
                                key: "brightness:" + connector
                                title: (displayLabel || Ki.KI18n.i18nd("orla", "Screen %1", index + 1)) +
                                    (enabled ? "" : root.s.displaysReady ? Ki.KI18n.i18nd("orla", " · Brightness unavailable") : Ki.KI18n.i18nd("orla", " · Checking…"))
                            }
                        }
                        DataState {
                            visible: !root.screenCount || !root.s.displaysReady
                            unresolved: !root.s.displaysReady
                            waiting: Ki.KI18n.i18nd("orla", "Reading display brightness…")
                            empty: root.screenCount ? Ki.KI18n.i18nd("orla", "Brightness unavailable") : Ki.KI18n.i18nd("orla", "No displays detected")
                        }
                    }
                    Column {
                        visible:body.view==="network"; spacing:root.md
                        Info { text:s.network?root.networkName+Ki.KI18n.i18nd("orla", " · Connected"):Ki.KI18n.i18nd("orla", "No network connection") }
                        Info { text:Ki.KI18n.i18nd("orla", "Interface    ")+(s.interface||"—") }
                        Info { text:"IPv4         "+(s.ip||"—") }
                        Option { label:Ki.KI18n.i18nd("orla", "Copy IPv4 address"); enabled:!!s.ip; onClicked:{ address.selectAll(); address.copy(); root.message(Ki.KI18n.i18nd("orla", "Address copied."), true) } }
                        TextEdit { id:address; Accessible.ignored: true; text:s.ip||""; visible:false; readOnly:true }
                    }
                    Column {
                        visible: body.view === "mouse"
                        spacing: root.sm
                        DataState {
                            visible: !root.devices.length; unresolved: p.mice == null
                            waiting: Ki.KI18n.i18nd("orla", "Finding devices…"); empty: Ki.KI18n.i18nd("orla", "No configurable mouse detected")
                        }
                        Option {
                            id: mouseSelector
                            objectName: "mouseSelector"
                            visible: !!root.mouse.id
                            enabled: root.devices.length > 1
                            label: root.mouse.name || ""
                            glyph: enabled ? "next" : ""
                            detail: enabled ? (root.mouseIndex + 1) + " / " + root.devices.length : ""
                            Accessible.expandable: true
                            Accessible.expanded: mouseMenu.visible
                            onEnabledChanged: if (!enabled && mouseMenu) mouseMenu.visible = false
                            onClicked: mouseMenu.visible ? mouseMenu.closeMenu() : mouseMenu.openMenu()
                            Keys.onDownPressed: mouseMenu.openMenu()
                            Keys.onEnterPressed: click()
                            Keys.onReturnPressed: click()
                        }
                        ListView {
                            id: mouseMenu
                            objectName: "mouseMenu"
                            Accessible.role: Accessible.List
                            Accessible.name: Ki.KI18n.i18nd("orla", "Pointing devices")
                            visible: false
                            width: body.width
                            height: Math.max(0, Math.min(count, 3) * (rowHeight + spacing) - spacing)
                            // Keep three rows inside the panel without a second scroll range.
                            readonly property real rowHeight: Math.min(root.listHeight, (scroll.height - mouseSelector.height) / 3 - spacing)
                            clip: true
                            spacing: root.sm
                            boundsBehavior: Flickable.StopAtBounds
                            model: visible ? root.devices : []
                            ScrollBar.vertical: OrlaScrollBar { id: deviceBar; ink: root.ink; duration: root.quick }
                            function openMenu() {
                                visible = true
                                forceLayout()
                                currentIndex = root.mouseIndex
                                positionViewAtIndex(currentIndex, ListView.Contain)
                                forceActiveFocus(Qt.TabFocusReason)
                                reveal.restart()
                            }
                            function closeMenu() {
                                visible = false
                                mouseSelector.forceActiveFocus(Qt.TabFocusReason)
                            }
                            function choose(index) {
                                if (index < 0 || index >= root.devices.length) return
                                root.mouseId = root.devices[index].id
                                closeMenu()
                            }
                            NumberAnimation {
                                id: reveal
                                target: mouseMenu; property: "opacity"
                                from: 0; to: 1; duration: root.quick; easing.type: Easing.OutCubic
                            }
                            Keys.onEscapePressed: closeMenu()
                            Keys.onTabPressed: closeMenu()
                            Keys.onBacktabPressed: closeMenu()
                            Keys.onReturnPressed: choose(currentIndex)
                            Keys.onEnterPressed: choose(currentIndex)
                            Keys.onSpacePressed: choose(currentIndex)
                            delegate: Option {
                                required property int index
                                required property var modelData
                                width: mouseMenu.width - deviceBar.gutter
                                height: mouseMenu.rowHeight
                                menuFocus: mouseMenu.activeFocus && ListView.isCurrentItem
                                label: modelData.name
                                choiceMode: true
                                selected: index === root.mouseIndex
                                detail: selected ? Ki.KI18n.i18nd("orla", "In use") : ""
                                focusPolicy: Qt.NoFocus
                                onClicked: mouseMenu.choose(index)
                            }
                        }
                        Level { visible: !!root.mouse.id && !mouseMenu.visible; width:600; key:"speed"; title:Ki.KI18n.i18nd("orla", "Pointer speed"); glyph:"mouse" }
                        Option { visible: !!root.mouse.id && !mouseMenu.visible; toggleMode:true; label:Ki.KI18n.i18nd("orla", "Natural scrolling"); selected:!!root.mouse.natural; detail:selected?Ki.KI18n.i18nd("orla", "Enabled"):Ki.KI18n.i18nd("orla", "Disabled"); onClicked:prefs.apply("natural",root.mouseIndex,0) }
                    }
                    Column {
                        visible:body.view==="keyboard" || body.view==="desktops"; spacing:root.sm
                        property bool keyboard:body.view==="keyboard"
                        DataState {
                            id: optionsState
                            readonly property var entries: parent.keyboard ? p.layouts : p.desktops
                            visible: !entries?.length; unresolved: entries == null
                            waiting: parent.keyboard ? Ki.KI18n.i18nd("orla", "Loading layouts…") : Ki.KI18n.i18nd("orla", "Loading desktops…")
                            empty: parent.keyboard ? Ki.KI18n.i18nd("orla", "No layouts available") : Ki.KI18n.i18nd("orla", "No desktops available")
                        }
                        Info { visible: !optionsState.visible; text:parent.keyboard?Ki.KI18n.i18nd("orla", "Current layout"):Ki.KI18n.i18nd("orla", "Switch desktop") }
                        Repeater {
                            model:parent.visible?(parent.keyboard?p.layouts:p.desktops)||[]:[]
                            Option {
                                required property int index
                                required property var modelData
                                choiceMode: true
                                label:modelData.name
                                selected:body.view==="keyboard"?index===p.layout:modelData.id===p.current
                                detail:selected?Ki.KI18n.i18nd("orla", "In use"):""
                                onClicked:prefs.apply(body.view==="keyboard"?"layout":"desktop",index,0)
                            }
                        }
                        Option { visible:!parent.keyboard; label:Ki.KI18n.i18nd("orla", "Add desktop"); glyph:"plus"; enabled:!p.pending && (p.desktops||[]).length<20; onClicked:prefs.apply("create",0,0) }
                    }
                    Column {
                        visible:body.view==="settings"; spacing:root.md
                        Level { width:600; title:Ki.KI18n.i18nd("orla", "Background opacity"); key:"opacity"; glyph:"dark" }
                        Option { label:Ki.KI18n.i18nd("orla", "Reset opacity"); detail:"48%"; onClicked:prefs.apply("opacity",0,48) }
                        Info { text:Ki.KI18n.i18nd("orla", "KWin blurs the background behind Orla.") }
                    }
                    Column {
                        visible:["dark","awake","night","notifications"].includes(body.view) && !notificationList.confirming
                        spacing:root.md
                        Info { visible: body.view !== "notifications"; text:({dark:Ki.KI18n.i18nd("orla", "Changes the Plasma color scheme."),awake:Ki.KI18n.i18nd("orla", "Prevents automatic sleep while enabled."),night:Ki.KI18n.i18nd("orla", "Uses the night light schedule set in KDE.")})[body.view]||"" }
                        Option {
                            toggleMode: true
                            label:body.view==="notifications"?Ki.KI18n.i18nd("orla", "Do not disturb"):root.titles[body.view]||""
                            selected:body.view==="notifications"?!!p.quiet:!!s[body.view]
                            enabled:body.view==="night"?!!s.nightAvailable:body.view!=="notifications" || p.quiet!==undefined
                            detail:!enabled?Ki.KI18n.i18nd("orla", "Unavailable"):selected?Ki.KI18n.i18nd("orla", "On"):Ki.KI18n.i18nd("orla", "Off")
                            onClicked:if(body.view==="notifications") prefs.apply("quiet",0,0); else controls.act(body.view,0)
                        }
                        NotificationHistory {
                            id: notificationList
                            onEmptied: backBtn.forceActiveFocus(Qt.TabFocusReason)
                            visible: body.view === "notifications" && root.opened
                            width: body.width
                            height: scroll.height - root.listHeight - root.md
                            tones: root.tones
                            fonts: root.fonts
                            duration: root.quick
                        }
                    }
                    Column {
                        visible: body.view === "notifications" && notificationList.confirming
                        spacing: root.md
                        OrlaNotice {
                            width: body.width; tones: root.tones; fonts: root.fonts
                            kind: OrlaNotice.Warning
                            title: Ki.KI18n.i18nd("orla", "Clear all listed notifications from Plasma?")
                            detail: Ki.KI18n.i18nd("orla", "This cannot be undone.")
                        }
                        Row {
                            spacing: root.sm
                            Decision {
                                id: cancelClear
                                objectName: "cancelClear"
                                hint: Ki.KI18n.i18nd("orla", "Cancel")
                                onVisibleChanged: if (visible) forceActiveFocus(Qt.TabFocusReason)
                                KeyNavigation.tab: applyClear
                                KeyNavigation.backtab: applyClear
                                onClicked: root.back()
                            }
                            Decision {
                                id: applyClear
                                objectName: "confirmClear"
                                selected: true; hint: clearButton.hint
                                onClicked: {
                                    notificationList.clearConfirmed()
                                    backBtn.forceActiveFocus(Qt.TabFocusReason)
                                }
                            }
                        }
                    }
                    Column {
                        visible:body.view==="monitor"; spacing:root.md
                        Repeater {
                            model:[[Ki.KI18n.i18nd("orla", "Processor"),s.cpu],[Ki.KI18n.i18nd("orla", "Memory"),s.ram]]
                            Column {
                                required property var modelData
                                spacing:root.sm
                                DataState {
                                    visible: !(modelData[1] >= 0)
                                    waiting: Ki.KI18n.i18nd("orla", "Measuring usage of ") + modelData[0].toLowerCase() + "…"
                                    empty: modelData[0] + Ki.KI18n.i18nd("orla", " unavailable")
                                }
                                Info { visible: modelData[1] >= 0; text: modelData[0] + "   " + modelData[1] + "%" }
                                OrlaMeter {
                                    width: 600; tones: root.tones; duration: root.quick
                                    visible: modelData[1] >= 0
                                    fraction: (modelData[1] || 0) / 100
                                    Behavior on fraction { NumberAnimation { duration: root.quick } }
                                }
                            }
                        }
                        Info { text:root.up }
                    }
                    Column {
                        visible:body.view==="power" && !root.confirm; spacing:root.sm
                        Option { label:Ki.KI18n.i18nd("orla", "Sleep"); glyph:"next"; onClicked:root.confirm="suspend" }
                        Option { label:Ki.KI18n.i18nd("orla", "Restart"); glyph:"next"; onClicked:root.confirm="reboot" }
                        Option { label:Ki.KI18n.i18nd("orla", "Shut down"); glyph:"next"; onClicked:root.confirm="shutdown" }
                    }
                    Column {
                        visible:body.view==="lock" || !!root.confirm; spacing:root.md
                        property string verb:({suspend:Ki.KI18n.i18nd("orla", "Sleep"),reboot:Ki.KI18n.i18nd("orla", "Restart"),shutdown:Ki.KI18n.i18nd("orla", "Shut down")})[root.confirm]||Ki.KI18n.i18nd("orla", "Lock")
                        OrlaNotice {
                            width: 600; tones: root.tones; fonts: root.fonts
                            title: ({ suspend: Ki.KI18n.i18nd("orla", "Put the computer to sleep?"), reboot: Ki.KI18n.i18nd("orla", "Restart the computer?"), shutdown: Ki.KI18n.i18nd("orla", "Shut down the computer?") })[root.confirm] || Ki.KI18n.i18nd("orla", "Lock the session?")
                            kind: ["reboot","shutdown"].includes(root.confirm) ? OrlaNotice.Warning : OrlaNotice.Info
                            detail: kind === OrlaNotice.Warning ? Ki.KI18n.i18nd("orla", "Save open files before continuing.") : ""
                        }
                        Row {
                            spacing: root.sm
                            Decision {
                                KeyNavigation.tab: accept
                                KeyNavigation.backtab: accept
                                hint: Ki.KI18n.i18nd("orla", "Cancel")
                                onVisibleChanged: if (visible) forceActiveFocus(Qt.TabFocusReason)
                                onClicked: root.back()
                            }
                            Decision {
                                id: accept
                                selected: true; hint: parent.parent.verb
                                onClicked: {
                                    const action = root.confirm || (body.view === "lock" ? "lock" : "")
                                    if (!action) return
                                    root.launch("")
                                    controls.act(action, 0)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    }
    OrlaNotice {
        id: notice
        tones: root.tones; fonts: root.fonts
        visible: timeout.running
        x: root.rail + 2 * root.md + (root.page ? root.rail : 0)
        width: root.page ? 568 : 408
        y: Math.max(0, (root.page ? 40 : 48) - height/2)
        MouseArea { anchors.fill: parent; onClicked: timeout.stop() }
        Timer { id: timeout; interval: 4500 }
    }
}
