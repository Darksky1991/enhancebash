# 项目指南

## 代码风格
- 使用 ShellCheck 做静态检查（如有 `.shellcheckrc`，按其配置执行）
- 在脚本中启用 bash 严格模式：`set -euo pipefail`
- 使用 4 个空格缩进以提升可读性
- 为所有变量展开加引号：`"$var"`，避免单词分割
- 在函数内部变量前使用 `local`，避免污染全局作用域

## 架构
这是一个采用模块化架构的 Bash 增强工具：
- 核心功能位于 `src/core.sh`
- 可复用工具函数位于 `src/lib/`
- 功能模块位于 `src/modules/`（实现后）
- 脚本按需动态 source 模块，避免加载未使用代码

## 构建与测试
- `make test` - 运行测试套件（添加测试后）
- `make lint` - 对所有 `.sh` 文件运行 ShellCheck
- `make install` - 安装到系统或用户 bin 目录
- `./tests/run_tests.sh` - 直接执行测试（存在测试时）

## 约定
- 函数命名：`namespace_function_name`（例如 `string_trim`、`file_exists`）
- 错误处理：失败时使用 `return 1`，并将错误信息通过 `echo` 输出到 stderr
- 文档说明：对复杂逻辑添加行内注释，尤其是正则表达式相关逻辑
- source 检测：使用 `[[ "${BASH_SOURCE[0]}" == "${0}" ]]` 区分脚本被 source 还是被直接执行
- 除非绝对必要，避免引入外部依赖；优先使用 bash 内建能力