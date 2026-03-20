---
description: "Use when creating or updating feature module scripts in modules/. Covers module boundaries, dependencies, and externally exposed function contracts."
name: "Modules Bash Guidelines"
applyTo: "modules/**/*.sh"
---
# modules 目录规则

## 适用范围
- 仅适用于 `modules/` 下按业务功能拆分的模块脚本。

## 模块边界
- 每个模块负责单一业务能力，不混合任务调度逻辑。
- 模块对外仅暴露 `enb_` 前缀函数，内部细节通过 `__` 私有函数隔离。

## 依赖规则
- 模块优先依赖 `lib/` 公共函数，避免重复实现。
- 避免模块之间形成循环依赖；如需复用，优先下沉到 `lib/`。
- source 其他文件时使用稳定相对路径，并在失败时返回错误。

## 接口约定
- 对外函数参数与返回值语义保持稳定，变更需同步更新 README 或模块文档。
- 可预期失败使用 `return 1`，错误信息输出到 stderr。

## 可维护性
- 复杂流程前添加简短注释，说明输入、输出与失败分支。
