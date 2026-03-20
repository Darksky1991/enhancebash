# Implementer 修复记录：review findings

日期：2026-03-20
输入来源：.results/reviewer/test-cases-results-review-20260320.md

## 修复摘要

已完成以下修复：
1. 修复 array 去重函数空元素崩溃问题。
2. 修复 date epoch 断言的时区脆弱性。
3. 扩充测试中的 stderr 契约覆盖。

## 变更文件

- lib/array.sh
- tests/lib/test_lib.sh
- .results/test-engineer/lib-test-report-20260320.md

## 核心修复点

- `enb_array_dedup`：对 associative array 的 key 使用前缀编码（`k:${value}`），避免空字符串 key 触发 `bad array subscript`。
- `date.from-epoch` 用例：使用运行时 `date -d '@86400' +%Y-%m-%d` 计算期望值，避免固定日期断言在不同时区误报。
- 新增 stderr 契约断言：
  - string: `enb_string_lower` 缺参
  - number: `enb_number_is_integer` 缺参
  - file: `enb_file_exists` 缺参
  - dir: `enb_dir_exists` 缺参
  - array: `enb_array_contains`/`enb_array_join` 缺参
  - date: `enb_date_to_epoch` 缺参

## 验证命令与结果

命令：
cd /home/fuyongju/enhancebash && bash -n lib/array.sh tests/lib/test_lib.sh tests/run_tests.sh && bash tests/run_tests.sh

结果：
- Test cases executed: 91
- Test failures: 0
- Exit code: 0
