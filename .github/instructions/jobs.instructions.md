---
description: "Use when building entry scripts or scheduled task scripts in jobs/. Covers argument parsing, orchestration flow, exit codes, and logging discipline."
name: "Jobs Bash Guidelines"
applyTo: "jobs/**/*.sh"
---
# jobs 目录规则

## 适用范围
- 仅适用于 `jobs/` 下任务入口脚本与调度脚本。
- `jobs/` 负责任务入口与实现脚本；配置集中在 `conf/` 管理。

## 入口脚本规范
- 入口脚本应显式启用 `set -euo pipefail`。
- 使用 `main` 函数组织流程，脚本末尾统一调用。
- 使用 `[[ "${BASH_SOURCE[0]}" == "${0}" ]]` 判断是否直接执行。

## 参数处理
- 明确必填参数、可选参数与默认值。
- 参数校验失败时输出用法说明并返回非 0 状态码。

## 编排与退出码
- 任务编排优先调用 `modules/` 能力，不在入口脚本堆叠复杂实现。
- 运行配置从 `conf/` 读取，`proc/` 仅用于状态数据读写，不放可执行流程脚本。
- 退出码语义清晰：`0` 成功，非 `0` 失败。
- 遇到可恢复错误应给出明确错误提示并返回失败码。

## 日志约束
- 仅输出必要日志，避免泄露敏感信息。
- 与 `log/` 目录配合时，日志路径应可配置。
