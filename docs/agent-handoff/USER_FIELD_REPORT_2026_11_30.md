# User-reported bench results (2026-11-30)

The user reported that they changed the aircraft's battery parameters for the 4S spare battery. The exact values after the change were **not read back by this agent**. The preceding read-only check found `BAT1_N_CELLS=6` with a 4S battery, `battery_status.voltage_v=13.41501`, `cell_count=6`, `remaining=0`, and `warning=3`; those values describe the **earlier** configuration, not the user's updated one.

The user also reported these physical observations:

1. Using the QGC Keyboard Joystick panel through the 4G link changed motor rotation.
2. Using the QGC Payload Control panel moved the servo.

These are **user-reported hardware tests**. They support that a non-neutral control command traversed the user's 4G path and affected a motor, and that a payload command affected the servo in the tested configuration. The agent did not independently observe the tests or capture the precise key, axis, motor output, actuator command, ACK, timing, or link topology during them. No claim is made that all keys, the configured 20 Hz rate at PX4, simultaneous keyboard/payload use, RC coexistence, armed focus-loss response, 4G-only loss Return, or mechanical end positions passed.

Before further bench work, read back the updated battery parameters and `battery_status`, compare measured battery and individual cell voltages with an independent meter, and confirm QGC no longer reports Emergency. No parameter write or flight-controller firmware change was performed by the agent.
