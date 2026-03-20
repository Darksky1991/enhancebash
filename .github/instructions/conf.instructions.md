---
description: "Use when creating or updating configuration files in conf/. Covers layering, environment overrides, and sensitive-data boundaries."
name: "Conf Configuration Guidelines"
applyTo: "conf/**"
---
# conf 目录规则

## 适用范围
- 仅适用于 `conf/` 下应用设定与任务编排配置文件。
- `conf/` 存放配置定义，不存放可执行业务脚本。

## 配置分层
- 基础默认配置与环境覆盖配置应分层组织，避免同文件混杂多环境差异。
- 推荐按任务或域拆分配置文件，名称需能体现用途。
- 多环境配置（如 `dev`、`uat`、`training`）应保持相同键结构，降低切换成本。

## 使用约束
- `jobs/` 和 `modules/` 读取 `conf/` 配置时，应约定缺省值与缺失处理策略。
- 配置项变更需同步更新文档，避免运行时语义漂移。
- 不在配置文件中嵌入大段流程逻辑。

## 安全与治理
- 敏感信息优先使用外部注入方式；若必须占位，使用脱敏示例值。
- 配置文件应可审计、可追踪，不将临时运行数据写回 `conf/`。
- 配置错误应在入口阶段尽早失败并输出明确错误提示。
