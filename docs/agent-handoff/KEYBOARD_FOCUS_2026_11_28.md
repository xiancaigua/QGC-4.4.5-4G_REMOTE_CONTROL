# Keyboard Joystick focus and stream update (2026-11-28)

## Change

- `src/FlightDisplay/KeyboardJoystickPanel.qml`: Keyboard Enabled is retained when the panel, QGC page, or window loses focus. Key states clear on focus loss. A 50 ms timer feeds the existing `Vehicle::virtualTabletJoystickValue()` path while the vehicle link is fresh and a physical joystick is not active, including when the Fly View is hidden. Re-entering Fly View or activating the QGC window restores keyboard focus without another Enable click.
- A lost vehicle link, or activation of a physical/touch joystick, ends the keyboard-control session and clears throttle. Reconnection requires a fresh Enable so the previous throttle cannot be replayed.
- For an armed vehicle, if focus remains lost for 15 seconds, the timer stops calling Vehicle. This deliberately hands loss handling to the aircraft's configured manual-input failsafe. It does not command Return or change PX4 parameters. The retained throttle is **not** a safe flight setpoint; no real flight use is authorized by this test.
- `src/FlightDisplay/FlyView.qml`: removed the full-screen click trap that called `stopControl()` on ordinary UI clicks.
- The panel distinguishes Keyboard ON/OFF, Focus ACTIVE/INACTIVE, Control Stream SENDING/STOPPED, and FC Receipt UNCONFIRMED. No standard MAVLink feedback in this implementation proves PX4 consumed a `MANUAL_CONTROL` sample, so the last label is intentionally never shown as CONFIRMED.
- `tools/mavlink_control_mock.py`: optional `--rc-input-mode` flag allows a local endpoint to simulate PX4 input-source parameter values. It does not touch the aircraft.

## Verification

- Qt 5.15.2 `qmllint` on the changed QML files: passed.
- Release qmake/JOM build with MSVC v142: passed; executable `D:/ROS2Android/QGC_modification/build-QGC4.4.5-current/staging/QGroundControl.exe` launched on 2026-11-28.
- After the link-loss reset correction, an independent Debug qmake/JOM build with MSVC v142 passed. The running Release executable predates this last correction; run the Release build script again after closing QGC before using that executable for testing.
- Runtime UI inspection of the new build with real link present: four status labels rendered, Keyboard remained OFF. No control input was sent to the real aircraft.
- Earlier local mock joint-control test on the preceding build captured neutral `MANUAL_CONTROL` at about 25 Hz and an independent actuator ACK. That capture does **not** verify this focus update.

## Still unverified

- New build: mock-endpoint stream continuity while opening dialogs, Arm UI, MAVLink Console, and Plan/Fly page switching. The attempted isolated UI rerun was interrupted by a Windows UI automation stall before the links were changed. The original Pixhawk and saved 4G automatic connection preferences were confirmed enabled afterward.
- PX4 1.16.0 `manual_control_setpoint.valid`, `data_source`, timestamp and axes; local mock is not PX4.
- Arm and unlock-slider path on an explicitly confirmed propeller-free bench or PX4 SITL. Never run that path against the connected aircraft without bench safety confirmation.
- Armed focus-loss timeout and actual PX4 manual-input failsafe response.

## Test setup

For the next local mock run, first isolate both real links in QGC settings and restart QGC. Confirm Fly View says Disconnected, then start `D:/ProgramData/anaconda3/python.exe tools/mavlink_control_mock.py --rc-input-mode 1`. Its UDP source binds only to `127.0.0.1:14560` and transmits to local QGC `127.0.0.1:14550`. Restore the original link preferences after testing. Never use the mock concurrently with a real Vehicle connection.
