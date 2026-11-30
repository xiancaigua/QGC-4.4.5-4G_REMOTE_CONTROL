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

The real flight controller's current receipt of the revised keyboard stream remains **unverified**. The `valid: False` sample was captured while Keyboard Joystick was OFF, so it does not establish a keyboard implementation failure. The next test requires a confirmed battery configuration and a healthy bench power state, then a disarmed Enable and repeated read-only `listener manual_control_input` / `listener manual_control_setpoint` checks while the stream is running. Do not arm while QGC reports battery Emergency.

The local mock endpoint was stopped before this real connection. In the preceding isolated mock run, QGC's Pixhawk auto-connect and saved 4G auto-connect preferences were temporarily disabled. The saved 4G link was connected manually during this check. An attempt to navigate to the Pixhawk preference was interrupted when user input was detected in the QGC window, so neither preference was restored in this session. Restore them when QGC can be operated without competing input. Do not record endpoint addresses or credentials in this public repository.
