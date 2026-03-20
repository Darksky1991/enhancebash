---
description: "Use when writing or managing temporary runtime artifacts in cache/. Covers lifecycle, cleanup policy, and non-source-of-truth boundaries."
name: "Cache Runtime Artifact Guidelines"
applyTo: "cache/**"
---
# cache 目录规则

## 适用范围
- 仅适用于 `cache/` 下运行时临时产物。
- `cache/` 不是配置真源，也不是长期状态归档目录。

## 生命周期
- 缓存文件应可重建，不依赖人工恢复。
- 产物命名建议包含任务名与时间片，便于定位和清理。
- 临时文件完成使用后应及时删除，避免长期堆积。

## 使用约束
- 业务逻辑不得依赖 `cache/` 唯一数据来源。
- 读取缓存失败时应支持回退路径（例如重算或回源读取）。
- 不将敏感信息长期保存在 `cache/`。

## 提交与清理
- 运行时缓存文件不应提交到版本库。
- 建议保留 `.gitkeep` 或示例说明文件，保证目录结构可见。
- 清理脚本应避免误删显式保留的示例文件（如 `.example`）。
