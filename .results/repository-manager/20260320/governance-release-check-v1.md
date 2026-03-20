# 仓库治理检查与发布前清单（v1）

日期：2026-03-20  
角色：Repository Manager  
范围：.github/copilot-instructions.md、README.md、.github/instructions/、.github/prompts/、.github/skills/、.github/agents/

## 治理范围与结论

- 已完成 `.github/copilot-instructions.md` 与目录规则的一致性核对，重点确认 `proc/`、`conf/`、`cache/` 语义一致。
- 已完成 `.github/instructions/`、`.github/prompts/`、`.github/skills/`、`.github/agents/` 引用关系与文件存在性核对。
- 结论：核心治理资产整体一致；发现 2 处文档状态与仓库事实不一致，已执行最小修复。

## 不一致项清单

1. `.github/copilot-instructions.md` 当前状态与实际仓库不一致  
   - 原描述为“尚未落地源码与测试实现”，但仓库已存在 `lib/` 与 `tests/`。
2. `README.md` 构建与测试说明与实际不一致  
   - 原描述将测试脚本视为“待落地后可用”，但 `./tests/run_tests.sh` 已可执行。

## 已修复项与待修复项

### 已修复

1. 更新 `.github/copilot-instructions.md`：
   - 修正文档“当前状态”为“已落地基础源码与测试脚本”。
   - 将 `./tests/run_tests.sh` 标注为“已可执行”。
2. 更新 `README.md`：
   - 修正“当前阶段”描述，反映已落地 `lib/` 与 `tests/`。
   - 修正“构建与测试”说明，明确 `./tests/run_tests.sh` 已可执行，`make` 系列待 Makefile 落地。

### 待修复

1. Makefile 尚未落地，`make test/lint/install` 仍不可用（非本次治理阻塞项）。
2. 可补充 `.results/` 治理产物索引页，便于跨角色检索（建议项）。

## 发布前检查清单

- [x] 目录语义一致性检查（proc/conf/cache）
- [x] 自定义资产引用闭环检查（instructions/prompts/skills/agents）
- [x] 文档状态与仓库实际一致性修复
- [x] 变更已归档到 `.results/`（本文件）
- [ ] 执行发布提交（本轮后续步骤）
- [ ] 记录提交日志（本轮后续步骤）

## 后续维护建议

1. 每次新增目录规则时，强制同步更新 `README.md` 与 `.github/copilot-instructions.md`。  
2. 在 CI 中增加“文档状态校验”任务，检查“已可执行/待落地”描述与仓库文件事实。  
3. 将 Repository Manager 发布前检查清单沉淀为模板，复用到后续迭代版本。  
4. 在 `.results/repository-manager/` 下按日期与版本归档，保持治理审计可追溯。
