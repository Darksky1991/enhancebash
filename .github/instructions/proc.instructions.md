---
description: "Use when maintaining process state files in proc/. Covers file naming, ownership, atomic writes, and cleanup constraints."
name: "Proc State Data Guidelines"
applyTo: "proc/**"
---
# proc 目录规则

## 适用范围
- 仅适用于 `proc/` 下进程状态数据与运行态快照文件。
- `proc/` 不承载业务实现脚本与流程编排逻辑。

## 数据内容与命名
- 推荐保存 `pid`、启动时间、最近心跳、健康状态等运行态信息。
- 文件命名应体现任务与语义，例如：`task_name.pid`、`task_name.state`、`task_name.health`。
- 临时锁或中间文件使用清晰后缀（如 `.lock`、`.tmp`），便于清理策略识别。

## 读写约束
- 状态文件应由 `jobs/` 或 `modules/` 通过统一逻辑写入，避免多个入口随意改写。
- 写入时优先采用原子替换策略（先写临时文件再 `mv`），减少并发读写不一致风险。
- 读取失败或字段缺失时返回非 0，并输出可定位的错误信息。

## 生命周期与清理
- `proc/` 中的数据是运行时状态，不作为配置真源。
- 任务停止或重启后，应清理失效状态文件，避免脏状态影响后续调度。
- 可长期保留的示例文件应显式标注（如 `.example`），避免被清理或忽略规则误删。
