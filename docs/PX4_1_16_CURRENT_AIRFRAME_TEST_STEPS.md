# 当前机体：PX4 1.16.0 无桨台架测试步骤

此清单是后续人工测试准备，不是已完成记录。测试前拆除螺旋桨，固定机体；QGC 不自动修改 PX4 参数、执行器映射或 HyperLTE 配置。

1. **记录基线**：读取飞控固件版本、机型、`SER_TEL1_BAUD`、`MAV_0_CONFIG`、`COM_RC_IN_MODE`、`COM_RC_LOSS_T`、`NAV_RCL_ACT`、`COM_DL_LOSS_T`、`NAV_DLL_ACT`、`COM_FAIL_ACT_T` 和相关例外位。用户报告 TELEM1 为 57600、`MAV_0_CONFIG=101`、MAVLink 2；以当前机体读数为准。记录 CUAV C-RTK 的定位/RTK 状态及 Home 点，不据此默认返航条件已满足。
2. **核对执行器**：在 Actuators 页面记录舵机物理引脚究竟是 AUX5 还是 MAIN5、该输出的 Function 是否为 `Peripheral via Actuator Set 1` 至 `Set 6` 的哪一个、同定时器组其他输出、PWM 最小/最大/失效值与独立供电。物理第 5 路不等于面板 Actuator 5。不要触碰电机输出映射。
3. **隔离链路**：先用 PX4 1.16 SITL 复测，再用无桨台架。正式 HyperLTE 测试时拔掉飞控 USB 数据线，确认 QGC TCP 连接到既有厂商服务，检查是否另有 GCS HEARTBEAT 来源。不要把地址、端口或账号写入公开报告。
4. **键盘**：在合适的飞控输入配置由用户确认后，核对 W/S、A/D、四方向键、组合键、反向键、自动重复、松键保持/回中、失焦、切车、断链和恢复后必须重新启用。记录 QGC 出站 `MANUAL_CONTROL` 与飞控实际采用的输入源，单有 QGC 出站包不足以判定接管。
5. **舵机**：根据已核对的 Function 选择面板 Actuator 编号，先用接近 0 的小幅度值逐步试探 OPEN/CLOSE；抓取 `COMMAND_LONG(187)`，确认只选中的参数为有限值，其余五个为 NaN，`param7=0`。记录 ACK、实际 PWM、机械位置、其他输出保持、连点与超时。ACK 不等于到位。
6. **联合操作**：预先配置舵机值并启用键盘，持续观察 `MANUAL_CONTROL` 的同时点击不夺焦的舵机发送按钮；记录同一 Vehicle/链路上的控制流、`COMMAND_LONG` 与 ACK。编辑舵机文本框会使键盘停控，重新启用后再测。若两个命令流相互阻塞或按键状态残留，停止后续台架试验。
7. **断链**：分别断开 HyperLTE、G20 RC、两者，以及保留另一 GCS HEARTBEAT 时断开 HyperLTE，核对 QGC 停发行为与 PX4 实际 failsafe/RTL 结果。不同飞行模式及例外位分别记录。QGC 的连接状态不能证明 HyperLTE 专用链路已断；不得依赖断链后的 QGC 指令返航。

每项保留时间、飞控日志、MAVLink 捕获、QGC 截图、当前参数快照和观察者结论。未经以上 SITL 与无桨台架验证，不进行真实飞机飞行测试。
