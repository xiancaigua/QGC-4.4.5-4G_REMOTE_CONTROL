# QGC 4.4.5 远控与载荷最新交接（2026-11-27）

分支 `feature/4g-control-payload`。本阶段以用户最新要求为准：PX4 固件固定为 1.16.0；不得修改飞控源码、编译/刷写固件或擅自改参数；HyperLTE TELEM1/TCP 配置不改。用户报告串口为 57600、`MAV_0_CONFIG=101`，尚未从本机体读回。舵机“第五路输出”是 AUX5 还是 MAIN5、映射到哪个 Peripheral via Actuator Set 功能仍需核对。

## 当前设计

- `KeyboardJoystickPanel.qml`：Mode 2 键位和 25 Hz `MANUAL_CONTROL` 发送路径保留。启用时油门按键松开保持；停控、失焦、切车或心跳/链路过期时复位。新增近期 HEARTBEAT、数据及控制样本状态。
- `PayloadControlPanel.qml` 与 `Vehicle::sendPayloadActuator()`：同一 Vehicle 的 `MAV_CMD_DO_SET_ACTUATOR` 命令；其余五个参数 NaN、`param7=0`，等待 ACK，超时不宣称舵机到位。新增近期 HEARTBEAT 门限和最近请求值。
- `FlightControlSourcePanel.qml`：已移除旧版的 `COM_RC_IN_MODE` 写入按钮和参数切换状态机。只显示读到的模式、RC RSSI 代理、MAVLink 接收时间、失联保护参数。此面板不能证明飞控实际采用哪个摇杆源。
- `Vehicle.h/.cc`：记录来自当前 Vehicle 的最近数据与飞控 HEARTBEAT 时间。`joystickLinkReady()` 增加 3.5 秒新鲜度检查；上行真实到达仍需飞控日志或台架验证。
- `docs/QGC_4G_CONTROL_CURRENT_STAGE_DESIGN.md`：代码结构、当前边界和未来控制源切换设计。

## 验证与遗留

测试结果更新于 `docs/4G_REMOTE_CONTROL_TEST_REPORT.md`。本阶段独立 Release 与 Debug 构建、QML 静态检查已通过；全套 Debug 单元测试在上次运行时失败并崩溃，原因未确定。旧版 QGC 仍在运行，新版 UI 启动与本地模拟端点联合测试尚未完成。不要把构建通过写成 PX4、HyperLTE 或舵机机械测试通过。没有 PX4 1.16 SITL/无桨台架、真实 4G/G20/RTK 联合测试。需要从当前飞控核对 `COM_RC_IN_MODE`、失联参数、TELEM1 串口参数、Actuators 物理输出映射、供电和机械限位。

此前 `REMOTE_CONTROL_2026_11_26.md` 记录了旧控制源写参数原型，**不代表当前代码**。这次用户没有授权推送 GitHub；保持改动在本地，待明确请求后再上传。
