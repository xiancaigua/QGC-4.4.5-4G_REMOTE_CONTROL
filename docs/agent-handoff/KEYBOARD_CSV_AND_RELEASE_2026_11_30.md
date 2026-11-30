# Keyboard CSV recording and Windows Release handoff (2026-11-30)

Branch: `feature/4g-control-payload`. PX4 firmware and parameters were not changed for this work.

## Keyboard recording

`KeyboardJoystickPanel.qml` provides Record / Stop Recording. The operator chooses a local folder; the file name is `KeyboardJoystick_yyyyMMdd_HHmmss_zzz.csv`. Recording is independent of Keyboard Enable. Rows are queued to a worker thread only after `Vehicle::sendMessageOnLinkThreadSafe` accepts a keyboard `MANUAL_CONTROL` message for the active link. Stop drains the queue, flushes and closes the file. The panel shows the recording state and the count of written rows.

CSV columns: `TimestampUTC,Roll,Pitch,Yaw,Throttle,X,Y,Z,R,MavlinkSeq`. The first four values are the QGC joystick values; X/Y/Z/R and sequence are taken from the outgoing MAVLink message. A row means QGC queued bytes to its link, not that PX4 received or acted on them. The user reported basic recording functionality working. The agent verified QML lint and the Release build, but did not independently complete a new CSV runtime test after this change.

## Windows Release deployment

`tools/windows/package-QGC4.4.5-release.ps1` packages the Release executable from `build-QGC4.4.5-current/staging` into `D:\ROS2Android\QGC_modification\QGC-4.4.5-4G-Release-Win64`. It runs Qt 5.15.2 `windeployqt` and includes GStreamer runtime DLLs, plugin DLLs, the plugin scanner, VC runtime DLLs, `Start_QGC.bat`, the license and SHA-256 file manifest. The build directory and binary package are not tracked in Git. `docs/WINDOWS_RELEASE_DEPLOYMENT.md` has the copy and startup instructions.

On the development PC, the launcher started QGC and the process loaded Qt, GStreamer, VC and plugin DLLs from the Release folder. GStreamer `rtspsrc` loaded from its `gstreamer-plugins` folder with an isolated PATH. A clean Windows x64 PC without development software and the HyperLTE video stream remain untested.

## Outstanding project checks

Full Debug unit tests previously failed and crashed; cause not established. The user reported 4G keyboard control changing motor rotation and payload control moving a servo. Combined keyboard/payload operation, G20 and 4G simultaneous input, 4G-only loss behavior, fail-safe Return, all key mappings, mechanical servo limits and clean-PC deployment still need controlled tests. The control-source panel is read-only and does not arbitrate RC versus MAVLink control.
