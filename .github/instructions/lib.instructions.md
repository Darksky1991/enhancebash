---
description: "Use when creating or modifying reusable Bash utility functions in lib/. Covers public/private naming, API boundaries, and safe sourced-library patterns."
name: "Lib Bash Guidelines"
applyTo: "lib/**/*.sh"
---
# lib 目录规则

## 适用范围
- 仅适用于 `lib/` 下可复用 Bash 工具函数。

## 命名与可见性
- 对外函数必须使用 `enb_` 前缀，格式为 `enb_namespace_action`。
- 私有函数必须使用 `__` 前缀。
- 文件级变量必须使用 `_` 前缀。

## 设计约束
- 一个文件聚焦一个领域（例如字符串、文件、数组）。
- 函数应保持无副作用，避免修改未声明的全局变量。
- 库函数只返回状态码和标准输出结果，不直接退出进程。

## 能力范围提示
- `lib/` 主要承载基础通用函数与可复用高阶能力。
- 高阶能力（如日志、邮件、数据库、节假日判断）应保持统一接口风格：对外 `enb_`，失败返回非 0 并输出 stderr。
- 目录能力演进优先通过新增模块化函数完成，避免在单文件堆叠无关能力。
- 加载后能在交互模式中直接调用，便于调试与验证，并具有提示和补完功能。
- 易于被其他脚本引用

## 错误处理
- 参数不合法或执行失败时，向 stderr 输出错误信息并 `return 1`。
- 错误信息包含函数名，便于定位，例如：`echo "enb_string_trim: invalid argument" >&2`。

## source 约定
- `lib/` 文件默认被 source，不在库文件中直接执行主流程。
- 不在库文件里强制设置 shell 选项（如 `set -euo pipefail`），由入口脚本统一控制执行环境。
