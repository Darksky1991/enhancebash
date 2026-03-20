# 项目指南

## 当前状态
- 仓库已落地基础源码与测试脚本，当前持续补充能力与完善治理规范。
- 目录与命名约定已生效，构建流程待 Makefile 落地后补齐。

## 项目目标
- 成为 Bash 脚本开发框架，提供可复用库，降低脚本编写与维护成本。
- 成为纯 Bash 实现、基于配置的任务部署调度管理平台，避免在不同任务脚本中重复维护变量与配置。

## 功能范围
- 基础通用函数库：文字、数字、日期、数组、文件、目录等处理能力。
- 高阶能力封装：日志输出、发送邮件、数据库访问、节假日判断等。
- 任务调度能力：基于 `systemctl` 与 `cron` 的任务管理封装。
- 服务任务治理：对 `server` 与 `daemon` 型任务进行状态监测、查看、重启与暂停。
- 日志治理能力：任务日志监测与归档（archive）。
- 多环境隔离：支持同一任务在 `dev`、`uat`、`training` 等环境独立运行与管理。

## 全局规则
- 使用 ShellCheck 做静态检查（如有 `.shellcheckrc`，按其配置执行）
- 在脚本中启用 bash 严格模式：`set -euo pipefail`
- 使用 4 个空格缩进以提升可读性
- 为所有变量展开加引号：`"$var"`，避免单词分割
- 在函数内部变量前使用 `local`，避免污染全局作用域
- 所有函数名和变量名使用 `snake_case`
- 私有函数以双下划线开头（例如 `__private_function`）
- 文件级变量以单下划线开头（例如 `_file_variable`）
- 公开函数命名均以 `enb_` 开头：`enb_namespace_function_name`
- 全局变量命名均以 `ENB_` 开头并全大写：`ENB_VARIABLE_NAME`
- 错误处理：失败时使用 `return 1`，并将错误信息通过 `echo` 输出到 stderr
- 对复杂逻辑添加行内注释，尤其是正则表达式相关逻辑
- 使用 `[[ "${BASH_SOURCE[0]}" == "${0}" ]]` 区分脚本被 source 还是直接执行
- 除非绝对必要，避免引入外部依赖；优先使用 bash 内建能力

## 目录架构
这是一个采用模块化架构的 Bash 增强工具，沿用当前仓库顶层目录：
- `jdk/`：运行环境或依赖相关目录（按实际内容补充）
- `jlib/`：项目级通用 Java 库（按实际内容补充）
- `lib/`：可复用 Bash 工具函数
- `modules/`：按功能拆分的模块脚本
- `jobs/`：自定义任务入口与实现脚本（含调度入口）
- `proc/`：进程状态数据目录（如 `pid`、时间戳、健康状态快照）
- `conf/`：应用设定与任务编排配置目录
- `cache/`：脚本运行临时产物目录（可清理、不可作为配置真源）
- `server/`：不同版本的服务运行目录（例如 `tomcat`）
- `webapps/`：Web 应用部署目录
- `log/`：运行日志目录（避免提交运行时日志）

## 分目录指引
- `lib/` 目录规则见 `.github/instructions/lib.instructions.md`
- `modules/` 目录规则见 `.github/instructions/modules.instructions.md`
- `jobs/` 目录规则见 `.github/instructions/jobs.instructions.md`
- `proc/` 目录规则见 `.github/instructions/proc.instructions.md`
- `conf/` 目录规则见 `.github/instructions/conf.instructions.md`
- `cache/` 目录规则见 `.github/instructions/cache.instructions.md`

## 构建与测试
- `make test` - 运行测试套件（添加测试后）
- `make lint` - 对所有 `.sh` 文件运行 ShellCheck（落地 Makefile 后可用）
- `make install` - 安装到系统或用户 bin 目录（落地 Makefile 后可用）
- `./tests/run_tests.sh` - 直接执行测试（已可执行）

## 文档同步
- 新增或调整目录规则时，同步更新 `README.md` 与对应 `.instructions.md`
- 当 Makefile 或测试脚本落地后，及时将上述命令标注为“已可执行”