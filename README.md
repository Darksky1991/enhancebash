# enhancebash

一个面向 Bash 工程化开发的增强工具仓库。

## 当前阶段

- 项目已落地基础 `lib/` 脚本与 `tests/` 测试套件，当前持续扩展能力与规范治理。
- 统一开发规则见 `.github/copilot-instructions.md`。

## 目标

- 成为一个`bash`脚本的开发框架，提供各种可复用的库，不用记忆各种代码写法
- 成为一个纯`bash`实现的基于配置的任务部署调度管理平台，无需将各种变量/配置在不同任务脚本中反复设置。

## 功能

- 基础常用函数，如文字/数字/日期/数组/文件/目录相关的处理
- 封装的高阶功能，如日志输出/发送邮件/数据库访问/节假日判断
- 基于`systemctl`和`cron`的定时任务管理封装
- 对`server`和`daemon`型任务的状态监测/查看/重启/暂停
- 对任务日志的监测和`archive`功能
- 实现多环境隔离功能，如同一个任务可以有`dev`,`uat`,`training`等多环境运行和管理

## 目录说明

- `jdk/`：用于存放不同版本的`jdk`或`jre`
- `jlib/`：项目级通用的`java`库
- `lib/`：本项目实现的各种`bash`库
- `modules/`：按功能拆分的模块脚本
- `jobs/`：用于存放自定义任务入口与实现脚本
- `proc/`：用于存放进程状态数据（如 `pid`、启动时间、健康状态快照）
- `conf/`：用于存放应用设定与任务编排配置
- `cache/`：用于存放脚本运行产生的临时产物（可清理）
- `server/`：用于存放不同版本的`server`,例如`tomcat`
- `webapps/`：Web 应用部署到这里
- `log/`：运行日志目录（不提交运行时日志）

## 开发约定

- 函数使用 `snake_case`，公开函数前缀为 `enb_`。
- 脚本启用 `set -euo pipefail`，并优先使用 bash 内建能力。
- 目录级规则（lib）：`.github/instructions/lib.instructions.md`
- 目录级规则（modules）：`.github/instructions/modules.instructions.md`
- 目录级规则（jobs）：`.github/instructions/jobs.instructions.md`
- 目录级规则（proc）：`.github/instructions/proc.instructions.md`
- 目录级规则（conf）：`.github/instructions/conf.instructions.md`
- 目录级规则（cache）：`.github/instructions/cache.instructions.md`

## 构建与测试（目标约定）

- `make test`
- `make lint`
- `make install`
- `./tests/run_tests.sh`

说明：`./tests/run_tests.sh` 已可执行，`make` 系列命令待 Makefile 落地后可用。
