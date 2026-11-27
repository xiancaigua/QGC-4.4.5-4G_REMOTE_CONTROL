# QGC 4.4.5 当前阶段设计（2026-11-27）

## 已有代码与边界

- `KeyboardJoystickPanel.qml` 按 40 ms 周期调用 `Vehicle::virtualTabletJoystickValue()`；Vehicle 使用 QGC 原有 `MANUAL_CONTROL` 路径。松开油门键时保持本次启用期间的油门值；停控/失焦/断链时清除按键并复位油门。本机实体游戏手柄与触摸摇杆启用时禁止键盘面板。
- `Vehicle::sendPayloadActuator()` 复用 `sendMavCommand()` 发送 `MAV_CMD_DO_SET_ACTUATOR`，选中执行器的参数给定有限值，其他五个值为 NaN，`param7=0`。`PayloadControlPanel.qml` 管理用户输入、ACK、超时和节流。
- `FlightControlSourcePanel.qml` 之前具有写入 `COM_RC_IN_MODE` 的按钮。当前任务要求 QGC 不自动修改该参数，因此本阶段移除切换入口，仅显示飞控参数、RC 信号代理和链路状态。
- 飞控、HyperLTE TCP 配置和物理输出映射均不由 QGC 更改。AUX5/MAIN5 与 `Peripheral via Actuator Set 1` 的对应关系必须在当前机体无桨台架核实。

## 本阶段改动

| 文件 | 责任 |
| --- | --- |
| `src/FlightDisplay/KeyboardJoystickPanel.qml` | 保持原键位、节拍与焦点保护；显示 Vehicle、HEARTBEAT、最近发送样本状态。 |
| `src/FlightDisplay/PayloadControlPanel.qml` | 显示链路/ACK/超时，记录最近发送值；在近期 HEARTBEAT 缺失时禁止指令。 |
| `src/FlightDisplay/FlightControlSourcePanel.qml` | 移除参数写入按钮与切换状态机，改为只读控制源及失联保护观察面板。 |
| `src/Vehicle/Vehicle.h/.cc` | 只增加接收时间读取接口和命令发送前的近期 HEARTBEAT 检查；复用现有 MAVLink 链路。 |
| `docs/*` | 测试证据、硬件核对项和控制源切换设计。 |

键盘和舵机共享当前 `Vehicle`。键盘 25 Hz 定时器与舵机异步 `sendMavCommand()` 不互相等待；舵机 OPEN/CLOSE/SEND 按钮不夺走键盘焦点，预先填好数值后可在键盘控制保持启用时点击发送。编辑文本框或选择执行器会移走键盘焦点并停控，必须重新点 Enable。舵机 ACK 只说明飞控命令处理结果。地面站所见下行 HEARTBEAT 与数据时间不能证明上行指令已送达飞控，也不能识别 HyperLTE 单独断开时是否有其他链路维持 GCS HEARTBEAT。

## 控制源切换的后续设计，不在本阶段执行

`COM_RC_IN_MODE` 是飞控参数，而键盘 Enable/Disable 仅控制 QGC 是否发 `MANUAL_CONTROL`。两者不能混称为控制权切换。在 PX4 1.16.0，模式 0 仅 RC、模式 1 仅 MAVLink；若参数为 1 且 4G 丢失，保留的 G20 SBUS 不会因此自动接管。未来若需要 Fly View 切换 UI，先单独设计操作员确认、目标输入有效证明、参数回读、实际输入源验证和断链恢复策略，经 SITL 与无桨台架验证后再决定是否允许写参数。当前 QGC 只显示参数，不写入。

PX4 1.16.0 执行器有限值更新逻辑见 [FunctionActuatorSet.hpp](https://github.com/PX4/PX4-Autopilot/blob/v1.16.0/src/lib/mixer_module/functions/FunctionActuatorSet.hpp)。
