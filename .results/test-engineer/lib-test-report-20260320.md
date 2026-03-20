# lib 测试报告（Test Engineer）

日期：2026-03-20
被测范围：lib/string.sh, lib/number.sh, lib/file.sh, lib/dir.sh, lib/array.sh, lib/date.sh, lib/init.sh
测试入口：tests/run_tests.sh -> tests/lib/test_lib.sh

## 测试范围

- 基础能力函数：string/number/file/dir/array/date 全部公开函数主路径。
- 错误路径：参数缺失、非法参数、目标不存在、非法范围、空分隔符等。
- 边界值：空串、空白串、边界数值（min/max）、闰年日期、负天数偏移。
- 回归与集成：init.sh 加载验证；跨模块组合调用。
- 场景化覆盖：
  - conf 缺省配置回退（文件缺失 -> 创建默认配置）
  - proc 状态文件写入/原子替换（tmp -> state）
  - cache 清理回退（清理主缓存后保留 fallback）

## 用例清单

- string：19 条
  - 正常：trim/contains/join/replace/split
  - 错误：trim 缺参、split 空分隔符
  - 边界：空 needle、空 prefix/suffix、纯空白
- number：17 条
  - 正常：is_integer/abs/min/max/clamp/in_range
  - 错误：非法范围 min>max
  - 边界：正负零、区间上下边界
- file/dir：23 条
  - 正常：exists/readable/writable/size/line_count/copy/move/delete/list
  - 错误：size 不存在、delete 目录、list 缺失目录
  - 边界：空文件、非空目录删除
- array：11 条
  - 正常：contains/length/join/dedup/reverse
  - 边界：dedup 包含空元素
- date：12 条
  - 正常：now/is_valid/add_days/diff_days/to_epoch/from_epoch
  - 错误：非法日期、非法偏移
  - 边界：闰年/非闰年、负偏移
- init + conf/proc/cache 场景：9 条
  - init 加载函数可用
  - conf 缺省回退
  - proc 状态文件原子写
  - cache 清理回退

总计：91 条

## 执行结果（通过/失败/跳过）

执行命令：
cd /home/fuyongju/enhancebash && bash -n tests/lib/test_lib.sh tests/run_tests.sh && bash tests/run_tests.sh

执行结果：
- 通过：91
- 失败：0
- 跳过：0
- 退出码：0

说明：
- 已修复 `enb_array_dedup` 空元素触发 bad array subscript 的缺陷。
- epoch 相关断言已改为环境确定性比较（由运行时 date 计算预期），避免时区差异导致误报。
- 已补充更多 stderr 契约断言（各模块缺参/失败路径）。

## 覆盖与缺口

已覆盖：
- 全部已实现 lib 模块的主路径、常见错误路径、关键边界条件。
- conf/proc/cache 的典型运行场景验证（基于 file/dir 组合能力）。
- init 聚合加载可用性与跨模块基础兼容性。

未覆盖/缺口：
- file/dir 权限异常（如 chmod 只读）路径未覆盖（当前环境策略限制 chmod）。
- date 在 DST 切换日的行为未覆盖。
- 超大输入规模性能测试未覆盖。

## 交接给 Reviewer 或 Implementer 的后续项

交接给 Implementer：
1. 当前回归已通过；后续若新增公开函数，需同步补充缺参 stderr 契约断言。
2. 如需跨时区稳定性更强，可在测试入口显式固定 `TZ=UTC` 再执行 epoch 相关用例。

交接给 Reviewer：
1. 重点审查 array 空元素语义是否纳入函数契约。
2. 确认修复不影响现有 dedup 保序行为与普通字符串元素路径。
