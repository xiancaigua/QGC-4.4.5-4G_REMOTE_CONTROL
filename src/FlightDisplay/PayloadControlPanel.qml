import QtQuick                  2.12
import QtQuick.Layouts          1.12
import Qt.labs.settings         1.0

import QGroundControl           1.0
import QGroundControl.Controls  1.0
import QGroundControl.Palette   1.0
import QGroundControl.ScreenTools 1.0

Item {
    id: panel

    property var vehicle: QGroundControl.multiVehicleManager.activeVehicle
    property var sourcePanel: null
    property bool expanded: false
    property real requestedX: parent.width - width - 20
    property real requestedY: sourcePanel ? sourcePanel.y + sourcePanel.height + 8 : ScreenTools.defaultFontPixelHeight * 11
    property bool commandPending: false
    property string resultText: qsTr("No command sent")
    property string commandName: ""
    property real lastRequestedValue: NaN
    property real heartbeatAgeMs: -1
    property real vehicleDataAgeMs: -1
    property bool commandLinkReady: false
    property int loadedActuatorNumber: 1
    property bool positionsReady: false
    property bool loadingPositions: false
    readonly property bool linkReady: !!vehicle && vehicle.px4Firmware &&
                                       !vehicle.vehicleLinkManager.communicationLost && commandLinkReady
    readonly property int actuatorNumber: actuatorSelect.currentIndex + 1

    width: Math.max(0, Math.min(parent.width - 20, ScreenTools.defaultFontPixelWidth * 50))
    height: expanded ? header.height + contentViewport.height + 16 : header.height
    x: Math.max(0, Math.min(Math.max(0, parent.width - width), requestedX))
    y: Math.max(0, Math.min(Math.max(0, parent.height - height), requestedY))
    z: QGroundControl.zOrderTopMost + 2
    visible: !QGroundControl.videoManager.fullScreen

    function parseActuatorValue(text) {
        if (!text || !text.trim().length) return NaN
        var value = Number(text)
        return isFinite(value) && value >= -1 && value <= 1 ? value : NaN
    }

    function savedValues() {
        try { return JSON.parse(positionSettings.positions) || {} }
        catch (error) { return {} }
    }

    function savePositions() {
        var values = savedValues()
        var key = String(loadedActuatorNumber)
        var positions = values[key] || {}
        var fields = [openValue, closeValue, customValue]
        var names = ["open", "close", "custom"]
        for (var i = 0; i < fields.length; ++i) {
            var parsed = parseActuatorValue(fields[i].text)
            if (isFinite(parsed)) positions[names[i]] = fields[i].text.trim()
            else if (fields[i].text.trim() === "") delete positions[names[i]]
        }
        values[key] = positions
        positionSettings.positions = JSON.stringify(values)
    }

    function loadPositions(actuator) {
        loadingPositions = true
        var positions = savedValues()[String(actuator)] || {}
        loadedActuatorNumber = actuator
        openValue.text = positions.open || ""
        closeValue.text = positions.close || ""
        customValue.text = positions.custom || ""
        loadingPositions = false
    }

    function sendValue(value, name) {
        if (!linkReady || commandPending || cooldown.running || !isFinite(value)) {
            resultText = qsTr("Command blocked: check link, range or pending ACK")
            return
        }
        savePositions()
        commandName = qsTr("Actuator %1 %2").arg(actuatorNumber).arg(name)
        commandPending = true
        resultText = qsTr("%1 queued; awaiting MAVLink ACK").arg(commandName)
        if (!vehicle.sendPayloadActuator(actuatorNumber, value)) {
            resetState(qsTr("Vehicle rejected send request"))
            return
        }
        lastRequestedValue = value
        if (commandPending) ackTimeout.start()
    }

    function resetState(message) {
        commandPending = false
        ackTimeout.stop()
        resultText = message
    }

    onVehicleChanged: {
        resetState(qsTr("Vehicle changed; command state cleared"))
        lastRequestedValue = NaN
        heartbeatAgeMs = -1
        vehicleDataAgeMs = -1
        commandLinkReady = false
    }
    onLinkReadyChanged: if (!linkReady) resetState(qsTr("Vehicle link lost"))

    Settings {
        id: positionSettings
        category: "PayloadControlPositions"
        property string positions: "{}"
    }

    Component.onCompleted: {
        loadPositions(actuatorNumber)
        positionsReady = true
    }

    Timer {
        interval: 500
        repeat: true
        running: !!panel.vehicle
        onTriggered: {
            var now = Date.now()
            var heartbeatTime = panel.vehicle.lastHeartbeatTimeMs()
            var vehicleDataTime = panel.vehicle.lastVehicleMessageTimeMs()
            panel.heartbeatAgeMs = heartbeatTime > 0 ? now - heartbeatTime : -1
            panel.vehicleDataAgeMs = vehicleDataTime > 0 ? now - vehicleDataTime : -1
            panel.commandLinkReady = panel.vehicle.joystickLinkReady()
        }
    }

    Connections {
        target: panel.vehicle
        onMavCommandResult: {
            if (command !== 187 || !panel.commandPending || !panel.vehicle ||
                    vehicleId !== panel.vehicle.id) return
            panel.commandPending = false
            ackTimeout.stop()
            cooldown.start()
            panel.resultText = failureCode === 0 && ackResult === 0 ?
                    qsTr("%1 ACK accepted; servo position not confirmed").arg(panel.commandName) :
                    qsTr("%1 failed (ACK %2, failure %3)").arg(panel.commandName).arg(ackResult).arg(failureCode)
        }
    }

    Timer { id: cooldown; interval: 750 }
    Timer {
        id: ackTimeout
        interval: 15000
        onTriggered: {
            panel.commandPending = false
            panel.resultText = qsTr("ACK timeout; output state unknown")
            cooldown.start()
        }
    }

    QGCPalette { id: pal; colorGroupEnabled: true }
    Rectangle {
        anchors.fill: parent
        radius: 5
        color: pal.window
        border.color: pal.text
        opacity: 0.93
    }

    Item {
        id: header
        width: parent.width
        height: ScreenTools.defaultFontPixelHeight * 2.8
        MouseArea {
            anchors.fill: parent
            property real grabX: 0
            property real grabY: 0
            onPressed: { grabX = mouse.x; grabY = mouse.y }
            onPositionChanged: if (pressed) {
                var point = mapToItem(panel.parent, mouse.x, mouse.y)
                panel.requestedX = point.x - grabX
                panel.requestedY = point.y - grabY
            }
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            QGCLabel { text: qsTr("Payload Control"); Layout.fillWidth: true }
            QGCLabel { text: panel.linkReady ? qsTr("LINK") : qsTr("OFFLINE") }
            QGCButton { text: panel.expanded ? "−" : "+"; onClicked: panel.expanded = !panel.expanded }
        }
    }

    Flickable {
        id: contentViewport
        visible: panel.expanded
        x: 8
        y: header.height + 4
        width: parent.width - 16
        height: Math.min(content.implicitHeight, ScreenTools.defaultFontPixelHeight * 22)
        contentWidth: width
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

      Column {
        id: content
        width: contentViewport.width
        spacing: 5

        QGCLabel { text: qsTr("PX4 Actuator Set 1 output") }
        QGCLabel { text: qsTr("Actuator number is a PX4 function, not physical AUX/MAIN pin number. Verify output 5 mapping first."); width: parent.width; wrapMode: Text.Wrap }
        QGCLabel { text: qsTr("Vehicle: %1; heartbeat: %2; data: %3")
                         .arg(panel.vehicle ? qsTr("connected") : qsTr("disconnected"))
                         .arg(panel.heartbeatAgeMs < 0 ? qsTr("unknown") : (panel.heartbeatAgeMs / 1000).toFixed(1) + "s ago")
                         .arg(panel.vehicleDataAgeMs < 0 ? qsTr("unknown") : (panel.vehicleDataAgeMs / 1000).toFixed(1) + "s ago")
                    width: parent.width; wrapMode: Text.Wrap }
        Row {
            spacing: 8
            QGCLabel { text: qsTr("Actuator") }
            QGCComboBox {
                id: actuatorSelect
                model: [1, 2, 3, 4, 5, 6]
                enabled: !panel.commandPending && !cooldown.running
                onActivated: {
                    panel.savePositions()
                    panel.loadPositions(panel.actuatorNumber)
                }
            }
        }
        QGCLabel { text: qsTr("Configure normalized positions [-1, 1] for this servo before use."); width: parent.width; wrapMode: Text.Wrap }
        Row {
            spacing: 5
            QGCLabel { text: qsTr("OPEN") }
            QGCTextField { id: openValue; width: ScreenTools.defaultFontPixelWidth * 8; placeholderText: qsTr("value"); onTextChanged: if (panel.positionsReady && !panel.loadingPositions) panel.savePositions() }
            QGCButton {
                text: qsTr("Send OPEN")
                focusPolicy: Qt.NoFocus
                enabled: panel.linkReady && !panel.commandPending && !cooldown.running &&
                         isFinite(panel.parseActuatorValue(openValue.text))
                onClicked: panel.sendValue(panel.parseActuatorValue(openValue.text), qsTr("OPEN"))
            }
        }
        Row {
            spacing: 5
            QGCLabel { text: qsTr("CLOSE") }
            QGCTextField { id: closeValue; width: ScreenTools.defaultFontPixelWidth * 8; placeholderText: qsTr("value"); onTextChanged: if (panel.positionsReady && !panel.loadingPositions) panel.savePositions() }
            QGCButton {
                text: qsTr("Send CLOSE")
                focusPolicy: Qt.NoFocus
                enabled: panel.linkReady && !panel.commandPending && !cooldown.running &&
                         isFinite(panel.parseActuatorValue(closeValue.text))
                onClicked: panel.sendValue(panel.parseActuatorValue(closeValue.text), qsTr("CLOSE"))
            }
        }
        Row {
            spacing: 5
            QGCLabel { text: qsTr("Custom") }
            QGCTextField { id: customValue; width: ScreenTools.defaultFontPixelWidth * 8; placeholderText: qsTr("value"); onTextChanged: if (panel.positionsReady && !panel.loadingPositions) panel.savePositions() }
            QGCButton {
                text: qsTr("Send")
                focusPolicy: Qt.NoFocus
                enabled: panel.linkReady && !panel.commandPending && !cooldown.running &&
                         isFinite(panel.parseActuatorValue(customValue.text))
                onClicked: panel.sendValue(panel.parseActuatorValue(customValue.text), qsTr("Custom"))
            }
        }
        QGCLabel { text: qsTr("Last requested value: %1 (actual position unknown)").arg(isNaN(panel.lastRequestedValue) ? qsTr("none") : panel.lastRequestedValue.toFixed(2)); width: parent.width; wrapMode: Text.Wrap }
        QGCLabel { text: qsTr("Positions are saved on this PC per actuator. Verify them after changing aircraft or hardware."); width: parent.width; wrapMode: Text.Wrap }
        QGCLabel { text: panel.resultText; width: parent.width; wrapMode: Text.Wrap }
        QGCLabel { text: qsTr("MAVLink ACK does not prove mechanical travel. Test without propellers."); width: parent.width; wrapMode: Text.Wrap }
      }
    }
}
