# Payload values and 4G shortcut handoff (2026-12-07)

Branch: `feature/4g-control-payload`. No PX4 source, firmware, parameters, HyperLTE configuration, keyboard control, or actuator command format changed.

## Changes

- `src/FlightDisplay/PayloadControlPanel.qml`: OPEN, CLOSE and Custom normalized values are saved in this PC's QGC settings per selected PX4 Actuator Set 1 function number (1–6). Valid values in [-1, 1] save as they change; clearing a field removes its saved value. On panel creation or actuator selection, the corresponding values load. Stored values are not tied to an aircraft; recheck them when changing aircraft, servo, linkage, or output mapping. Loading a value never sends a servo command.
- `src/ui/toolbar/MainToolBar.qml`: Fly View top-left button finds an existing non-dynamic TCP link configuration whose name contains `4G`. The button uses QGC LinkManager's existing connect path and the existing link's disconnect path. If no matching profile exists, the button opens Application Settings. It stores no network address in source code.

## Verification

- Qt 5.15.2 `qmllint` for both QML files: pass.
- `git diff --check`: pass (Git reported only line-ending conversion warning).
- Windows x64 Release build with MSVC v142, GStreamer 1.18.1 and JOM: pass. Executable at `D:\ROS2Android\QGC_modification\build-QGC4.4.5-current\staging\QGroundControl.exe`.
- UI startup: pass. The top-left button appeared as `4G Connect` for the existing saved profile.
- Local persistence: entered 0.23 in OPEN while disconnected, verified the setting was written, restarted QGC and observed 0.23 restored. Cleared the temporary test value and verified the saved field was removed. No actuator command was sent.
- Quick link: clicking `4G Connect` initiated the existing TCP profile and QGC reported `Remote host closed`; clicking `4G Disconnect` stopped the link object and the button returned to `4G Connect`. A successful 4G connection was not verified in this run.
- Portable Release: packaged to `D:\ROS2Android\QGC_modification\QGC-4.4.5-4G-Release-Win64-20261207` (1123 files, 270122571 bytes), launched via `Start_QGC.bat` from that directory. Clean-PC deployment remains unverified.

No GitHub push was performed. Do not commit build output, user settings, credentials, or the HyperLTE manual.
