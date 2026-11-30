# Real PX4 bench read-only check (2026-11-30)

## Conditions

- QGC Release executable: `D:/ROS2Android/QGC_modification/build-QGC4.4.5-current/staging/QGroundControl.exe`.
- User reported propellers removed and aircraft secured. Spare battery cell count was not yet confirmed.
- QGC battery display showed 14.05 V, 0% remaining, `Emergency`. Keyboard Joystick was OFF. No Arm, unlock, parameter write, or manual-control test was performed against the real aircraft.
- The saved QGC `4G` link showed `Disconnect`, so that link was active. A concurrent wired route was not isolated or ruled out.

## Read-only PX4 shell observations

- `param show COM_RC_IN_MODE` returned `3` (saved). This is the aircraft's actual setting; it was not modified.
- `listener input_rc` returned `never published` during this session. This does not prove the RC hardware is absent; it only describes the observed topic state.
- `listener manual_control_input` returned a historical MAVLink source sample (`data_source: 2`, `valid: True`), but the timestamp was approximately 224,368 seconds old. It is **not** evidence of current valid input.
- `listener manual_control_setpoint` returned a historical sample (`data_source: 2`, `valid: False`, throttle `-0.132`), approximately 224,093 seconds old. The selected setpoint was not updating at the time of the check.

## Result and next check

The initial `valid: False` sample was captured while Keyboard Joystick was OFF, so it does not establish a keyboard implementation failure. Do not arm while QGC reports battery Emergency.

The local mock endpoint was stopped before this real connection. In the preceding isolated mock run, QGC's Pixhawk auto-connect and saved 4G auto-connect preferences were temporarily disabled. The saved 4G link was connected manually during this check. Pixhawk auto-connect was restored later on 2026-11-30. Saved 4G auto-connect remains disabled because editing that profile while connected was unavailable; the active 4G connection was left intact. Do not record endpoint addresses or credentials in this public repository.

## Disarmed neutral-stream test later on 2026-11-30

The user confirmed they were no longer operating the QGC window and requested real PX4 receipt verification. QGC still showed `Not Ready`, battery 0%, and an active `4G` link. With propellers reported removed and the aircraft secured, Keyboard Joystick was enabled briefly with **no control keys pressed** and throttle at zero. No Arm, unlock, parameter write, directional input, or payload command was performed.

- Fly View displayed `Keyboard: ON` and `Control Stream: SENDING`.
- After opening Analyze Tools and MAVLink Console, `listener manual_control_input` returned `timestamp: 250196635147` (0.061471 s old), `valid: True`, `data_source: 2`, roll/pitch/yaw 0, throttle -1.00000.
- `listener manual_control_setpoint` returned `timestamp: 250208220313` (0.021280 s old), `valid: True`, `data_source: 2`, same neutral axes.
- A second setpoint query returned `timestamp: 250223092567` (0.020384 s old), `valid: True`, `data_source: 2`. The timestamp advanced by about 14.87 seconds while the QGC console page was open, confirming the neutral stream continued across that page switch.
- Returned to Fly View and clicked Disable. It showed `Keyboard: OFF` and `Control Stream: STOPPED`.

**Conclusion:** The real PX4 accepted a current MAVLink manual-control stream from this QGC build, and selected it as a valid manual-control setpoint during the disarmed neutral test. This check does not establish the exclusive physical path through HyperLTE, exact 20 Hz receiver rate, nonzero axis mapping, RC coexistence, Arm/unlock behavior, or armed focus-loss behavior. The QGC panel still displays `FC Receipt: UNCONFIRMED` because it has no automatic PX4 receipt feedback; the confirmation above came from a separate read-only PX4 shell check.
