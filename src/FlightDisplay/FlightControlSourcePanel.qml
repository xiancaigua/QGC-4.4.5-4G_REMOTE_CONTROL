import QtQuick                  2.12
import QtQuick.Layouts          1.12

import QGroundControl           1.0
import QGroundControl.Controls  1.0
import QGroundControl.Palette   1.0
import QGroundControl.ScreenTools 1.0

Item {
    id: panel

    property var vehicle: QGroundControl.multiVehicleManager.activeVehicle
    property var keyboardPanel: null
    property bool expanded: false
    property real requestedX: parent.width - width - 20
    property real requestedY: keyboardPanel ? keyboardPanel.y + keyboardPanel.height + 8 : ScreenTools.defaultFontPixelHeight * 8
    property real heartbeatAgeMs: -1
    property real vehicleDataAgeMs: -1
    property var modeFact: vehicle && vehicle.parameterManager.parametersReady &&
                           vehicle.parameterManager.parameterExists(-1, "COM_RC_IN_MODE") ?
                           vehicle.parameterManager.getParameter(-1, "COM_RC_IN_MODE") : null
    readonly property bool linkReady: !!vehicle && vehicle.px4Firmware &&
                                       !vehicle.vehicleLinkManager.communicationLost &&
                                       heartbeatAgeMs >= 0 && heartbeatAgeMs < 3500 &&
                                       vehicleDataAgeMs >= 0 && vehicleDataAgeMs < 3500
    readonly property bool rcReported: linkReady && vehicle.rcRSSI > 0 && vehicle.rcRSSI < 255
    readonly property int selectedMode: modeFact ? Number(modeFact.rawValue) : -1

    width: Math.max(0, Math.min(parent.width - 20, ScreenTools.defaultFontPixelWidth * 52))
    height: expanded ? header.height + contentViewport.height + 12 : header.height
    x: Math.max(0, Math.min(Math.max(0, parent.width - width), requestedX))
    y: Math.max(0, Math.min(Math.max(0, parent.height - height), requestedY))
    z: QGroundControl.zOrderTopMost + 2
    visible: !QGroundControl.videoManager.fullScreen

    function sourceName(mode) {
        if (mode === 0) return qsTr("RC only")
        if (mode === 1) return qsTr("MAVLink joystick only")
        if (mode === 2) return qsTr("RC / MAVLink fallback")
        if (mode === 3) return qsTr("First valid source")
        if (mode === 4) return qsTr("Manual input disabled")
        if (mode > 4) return qsTr("Other mode (%1)").arg(mode)
        return qsTr("Unknown")
    }

    onVehicleChanged: {
        heartbeatAgeMs = -1
        vehicleDataAgeMs = -1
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
        }
    }

    onExpandedChanged: if (expanded && linkReady && vehicle.parameterManager.parametersReady) {
        var names = ["COM_RC_IN_MODE", "COM_DL_LOSS_T", "NAV_DLL_ACT", "COM_FAIL_ACT_T",
                     "COM_DLL_EXCEPT", "COM_RC_LOSS_T", "NAV_RCL_ACT", "COM_RCL_EXCEPT"]
        for (var i = 0; i < names.length; ++i)
            if (vehicle.parameterManager.parameterExists(-1, names[i]))
                vehicle.parameterManager.refreshParameter(-1, names[i])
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
            QGCLabel { text: qsTr("Control & Link Status"); Layout.fillWidth: true }
            QGCLabel { text: panel.sourceName(panel.selectedMode) }
            QGCButton { text: panel.expanded ? "−" : "+"; onClicked: panel.expanded = !panel.expanded }
        }
    }

    Flickable {
        id: contentViewport
        visible: panel.expanded
        x: 8
        y: header.height + 4
        width: parent.width - 16
        height: Math.min(content.implicitHeight, ScreenTools.defaultFontPixelHeight * 18)
        contentWidth: width
        contentHeight: content.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

      Column {
        id: content
        width: contentViewport.width
        spacing: 4

        QGCLabel { text: qsTr("RC signal: %1").arg(panel.rcReported ? qsTr("reported (%1%)").arg(panel.vehicle.rcRSSI) : qsTr("invalid or unknown")) }
        QGCLabel { text: qsTr("Vehicle: %1").arg(panel.vehicle ? qsTr("connected") : qsTr("disconnected")) }
        QGCLabel { text: qsTr("MAVLink: %1").arg(panel.linkReady ? qsTr("recent vehicle data") : qsTr("stale or unavailable")) }
        QGCLabel { text: qsTr("Last HEARTBEAT: %1").arg(panel.heartbeatAgeMs < 0 ? qsTr("unknown") : (panel.heartbeatAgeMs / 1000).toFixed(1) + "s ago") }
        QGCLabel { text: qsTr("Last vehicle data: %1").arg(panel.vehicleDataAgeMs < 0 ? qsTr("unknown") : (panel.vehicleDataAgeMs / 1000).toFixed(1) + "s ago") }
        QGCLabel { text: qsTr("Local receive time: %1").arg(panel.vehicleDataAgeMs < 0 ? qsTr("unknown") : new Date(panel.vehicle.lastVehicleMessageTimeMs()).toLocaleTimeString()) }
        QGCLabel { text: qsTr("Keyboard stream: %1").arg(panel.keyboardPanel && panel.keyboardPanel.streamReady() ? qsTr("recent samples") : qsTr("not ready")) }
        QGCLabel { text: qsTr("COM_RC_IN_MODE: %1").arg(panel.sourceName(panel.selectedMode)); wrapMode: Text.Wrap; width: parent.width }
        QGCLabel { text: qsTr("Control source is read only here. Keyboard Enable only starts QGC output; it does not change PX4 input selection."); width: parent.width; wrapMode: Text.Wrap }
        QGCLabel {
            text: qsTr("RC RSSI and parameter value do not prove which stick input PX4 uses.")
            wrapMode: Text.Wrap; width: parent.width
        }

        Rectangle { width: parent.width; height: 1; color: pal.text; opacity: 0.5 }
        QGCLabel { text: qsTr("4G Link Failsafe Status") }
        QGCLabel { text: qsTr("GCS heartbeat at PX4: not exposed by standard QGC telemetry"); wrapMode: Text.Wrap; width: parent.width }
        QGCLabel { text: qsTr("HyperLTE-only outage: cannot distinguish if another GCS heartbeat remains"); wrapMode: Text.Wrap; width: parent.width }
        QGCLabel { text: qsTr("COM_DL_LOSS_T: %1 s").arg(panel.parameterValue("COM_DL_LOSS_T")) }
        QGCLabel { text: qsTr("NAV_DLL_ACT: %1 (%2)").arg(panel.parameterValue("NAV_DLL_ACT")).arg(isNaN(panel.parameterNumber("NAV_DLL_ACT")) ? qsTr("unknown") : panel.parameterNumber("NAV_DLL_ACT") === 2 ? qsTr("Return") : qsTr("not Return")) }
        QGCLabel { text: qsTr("COM_FAIL_ACT_T: %1 s").arg(panel.parameterValue("COM_FAIL_ACT_T")) }
        QGCLabel { text: qsTr("COM_DLL_EXCEPT: %1").arg(panel.parameterValue("COM_DLL_EXCEPT")) }
        QGCLabel { text: qsTr("Data-link exception in current mode: %1").arg(panel.exceptionStatus("COM_DLL_EXCEPT")); width: parent.width; wrapMode: Text.Wrap }
        QGCLabel { text: qsTr("COM_RC_LOSS_T: %1 s").arg(panel.parameterValue("COM_RC_LOSS_T")) }
        QGCLabel { text: qsTr("NAV_RCL_ACT: %1").arg(panel.parameterValue("NAV_RCL_ACT")) }
        QGCLabel { text: qsTr("COM_RCL_EXCEPT: %1").arg(panel.parameterValue("COM_RCL_EXCEPT")) }
        QGCLabel { text: qsTr("Manual-input exception in current mode: %1").arg(panel.exceptionStatus("COM_RCL_EXCEPT")); width: parent.width; wrapMode: Text.Wrap }
        QGCLabel { text: qsTr("Exception masks: inspect in Vehicle Setup; this panel does not change failsafe parameters."); wrapMode: Text.Wrap; width: parent.width }
      }
    }

    function parameterNumber(name) {
        if (!vehicle || !vehicle.parameterManager.parametersReady ||
                !vehicle.parameterManager.parameterExists(-1, name)) return NaN
        return Number(vehicle.parameterManager.getParameter(-1, name).rawValue)
    }
    function parameterValue(name) {
        var value = parameterNumber(name)
        return isNaN(value) ? qsTr("unavailable") : value
    }
    function exceptionStatus(name) {
        var mask = parameterNumber(name)
        if (isNaN(mask) || !vehicle) return qsTr("unknown / parameter unavailable")
        var mode = String(vehicle.flightMode).toLowerCase()
        var bit = mode.indexOf("mission") >= 0 ? 0 :
                  mode.indexOf("hold") >= 0 ? 1 :
                  mode.indexOf("offboard") >= 0 ? 2 : -1
        if (bit < 0) return qsTr("no listed exception for %1").arg(vehicle.flightMode)
        return (mask & (1 << bit)) ? qsTr("YES, masked in %1").arg(vehicle.flightMode) :
                                    qsTr("not masked in %1").arg(vehicle.flightMode)
    }
}
