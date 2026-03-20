# PRD：lib/ 基础工具函数库实现

> **状态**：待架构师评审  
> **优先级**：P0 (string/number/file/dir) → P1 (date/array) → P2 (log/mail/db/holiday)  
> **文档版本**：2026-03-20

---

## 1. 目标与背景

`lib/` 是 enhancebash 框架的核心基础层，提供可被任意脚本 source 的纯 Bash 实现工具函数。

**背景**：当前 `lib/` 目录为空，没有任何实现。用户每次写脚本都需手动重复处理字符串修饰、文件检查等低级操作，维护成本高、风格不统一。

**目标**：
- 覆盖 Bash 脚本开发中最高频的基础操作场景
- 提供统一的函数命名、错误规范和接口契约，降低使用记忆成本
- 加载后可在交互模式中直接调用，支持调试与补全

---

## 2. 范围与非范围

### 在范围内（In Scope）
| 优先级 | 文件 | 能力描述 |
|--------|------|----------|
| P0 | `lib/string.sh` | 字符串修饰、包含判断、大小写、拆分、拼接 |
| P0 | `lib/number.sh` | 整数/浮点判断、大小比较、范围约束 |
| P0 | `lib/file.sh` | 文件存在/权限/大小/空判断、复制移动删除 |
| P0 | `lib/dir.sh` | 目录存在/创建/清理/列举 |
| P1 | `lib/array.sh` | 包含判断、去重、拼接、反转 |
| P1 | `lib/date.sh` | 日期格式化、加减天数、有效性校验、epoch 转换 |
| P2 | `lib/log.sh` | 分级日志输出（info/warn/error/debug），可控日志级别 |
| P2 | `lib/mail.sh` | 邮件发送封装 |
| P2 | `lib/db.sh` | 数据库访问封装 |
| P2 | `lib/holiday.sh` | 节假日判断 |

### 不在范围内（Out of Scope）
- 不实现 `modules/`、`jobs/`、`conf/` 层逻辑
- 不引入 Python/Node/外部二进制依赖（P0/P1 阶段）
- 不在 lib 中处理任何调度或进程管理
- 不在 lib 文件中调用 `exit`
- 不在 lib 文件顶层设置 `set -euo pipefail`

---

## 3. 用户故事

### US-1：字符串工具（P0）
> 作为 Bash 脚本开发者，我希望能用统一的函数处理字符串的修剪、包含判断、大小写转换，避免每次手写正则。

### US-2：数字工具（P0）
> 作为 Bash 脚本开发者，我希望能用函数验证变量是否为整数、是否在合法范围内，而不是每次手写 `[[ "$x" =~ ^[0-9]+$ ]]`。

### US-3：文件操作工具（P0）
> 作为 Bash 脚本开发者，我希望能通过语义化函数检查文件是否存在、可读、可写，以及执行安全的复制/删除操作，而不是散落的 `[[ -f ... ]]`。

### US-4：目录操作工具（P0）
> 作为 Bash 脚本开发者，我希望能用一行命令确保目录存在（不存在则创建），以及安全清理空目录，而不需要每次重复写 `mkdir -p`。

### US-5：数组工具（P1）
> 作为 Bash 脚本开发者，我希望能对 Bash 数组做包含判断、去重等操作，避免每次手写 for 循环。

### US-6：日期工具（P1）
> 作为 Bash 脚本开发者，我希望能获取当前日期、对日期加减天数、校验日期有效性，而不依赖平台差异的 `date` 选项。

### US-7：日志工具（P2）
> 作为 Bash 脚本开发者，我希望调用 `enb_log_info "消息"` 就能得到带时间戳、级别、颜色的日志输出，支持通过环境变量控制最低输出级别。

---

## 4. 验收标准（Given / When / Then）

### 4.1 string.sh

**AC-S1：trim 函数**
- Given：字符串 `"  hello  "`
- When：调用 `enb_string_trim "  hello  "`
- Then：stdout 输出 `hello`，退出码为 0

**AC-S2：空参数处理**
- Given：调用 `enb_string_trim` 不传参数
- When：函数执行
- Then：stderr 包含 `enb_string_trim:`，退出码为 1

**AC-S3：contains 判断**
- Given：`enb_string_contains "foobar" "bar"` 和 `enb_string_contains "foobar" "baz"`
- Then：前者退出码 0，后者退出码 1

---

### 4.2 number.sh

**AC-N1：is_integer 判断**
- Given：`enb_number_is_integer "42"` / `enb_number_is_integer "3.14"` / `enb_number_is_integer "abc"`
- Then：第一个退出码 0，后两个退出码 1

**AC-N2：in_range 判断**
- Given：`enb_number_in_range 5 1 10` / `enb_number_in_range 15 1 10`
- Then：前者退出码 0，后者退出码 1

**AC-N3：clamp 输出**
- Given：`enb_number_clamp 15 1 10`
- Then：stdout 输出 `10`，退出码 0

---

### 4.3 file.sh

**AC-F1：exists 判断**
- Given：存在的文件路径 / 不存在的路径
- When：调用 `enb_file_exists`
- Then：前者退出 0，后者退出 1

**AC-F2：size 输出**
- Given：指定文件
- When：调用 `enb_file_size "/path/to/file"`
- Then：stdout 输出字节数（纯数字），退出码 0

**AC-F3：不存在文件的错误处理**
- Given：不存在的路径
- When：调用 `enb_file_size "/nonexistent"`
- Then：stderr 含函数名，退出码 1

---

### 4.4 dir.sh

**AC-D1：ensure 幂等性**
- Given：不存在的目录路径
- When：连续调用 `enb_dir_ensure` 两次
- Then：两次均退出码 0，目录被创建且重复调用不报错

**AC-D2：is_empty 判断**
- Given：空目录 / 含文件目录
- When：调用 `enb_dir_is_empty`
- Then：前者退出 0，后者退出 1

---

### 4.5 array.sh

**AC-A1：contains 判断**
- Given：`enb_array_contains "b" "a" "b" "c"` / `enb_array_contains "x" "a" "b" "c"`
- Then：前者退出 0，后者退出 1

**AC-A2：join 输出**
- Given：`enb_array_join "," "a" "b" "c"`
- Then：stdout 输出 `a,b,c`

---

### 4.6 date.sh

**AC-DT1：now 格式**
- Given：调用 `enb_date_now`
- Then：stdout 输出格式为 `YYYY-MM-DD`，退出码 0

**AC-DT2：is_valid 校验**
- Given：`enb_date_is_valid "2026-02-30"` / `enb_date_is_valid "2026-03-20"`
- Then：前者退出 1，后者退出 0

**AC-DT3：add_days 计算**
- Given：`enb_date_add_days "2026-03-20" 10`
- Then：stdout 输出 `2026-03-30`

---

### 4.7 所有 lib 文件通用约束

**AC-G1：无顶层副作用**
- When：对任意 lib 文件执行 `bash -n lib/xxx.sh`（语法检查）且 source 后不打印任何输出
- Then：无错误，无 stdout 输出

**AC-G2：无 exit 调用**
- When：grep 所有 lib/*.sh 文件中的 `exit `
- Then：无匹配（或仅在 `BASH_SOURCE` 守卫内部用于直接执行保护）

**AC-G3：错误信息规范**
- When：触发任何 lib 函数的错误路径
- Then：stderr 包含函数名前缀，退出码非 0

---

## 5. 优先级

| 优先级 | 文件 | 理由 |
|--------|------|------|
| **P0** | string.sh, number.sh, file.sh, dir.sh | 最高频场景，其他所有模块均依赖这四个文件 |
| **P1** | date.sh, array.sh | 常用但非阻塞，P0 完成后立即跟进 |
| **P2** | log.sh, mail.sh, db.sh, holiday.sh | 依赖外部工具或较复杂状态，后续单独规划 |

---

## 6. 风险与依赖

| 风险 | 概率 | 影响 | 缓解措施 |
|------|------|------|----------|
| `date` 命令 macOS/Linux 跨平台差异 | 中 | date.sh 行为不一致 | 优先 Linux，文档注明平台限制，date.sh 内部统一用 `date -d` |
| 浮点数运算 bash 不支持 | 高 | number.sh 无法直接做浮点运算 | 明确 P0 仅支持整数，浮点通过 `bc` 或 `awk` 封装并文档标注依赖 |
| lib 文件被直接执行（非 source） | 低 | 无副作用但不符合设计 | 每个文件加 `BASH_SOURCE` 守卫提示用法 |
| 函数命名冲突 | 低 | 覆盖主调脚本已有函数 | enb_ 前缀已规避，文档说明 source 顺序 |

---

## 7. 交接给 Architect 的输入清单

### 设计输入

1. **按文件定义函数契约**：每个 lib 文件的函数签名（函数名、参数语义、stdout 含义、退出码语义）
2. **跨文件依赖规则**：lib 文件之间能否互相 source？建议定义加载顺序或独立原则
3. **参数传递约定**：数组参数如何透传（`"${arr[@]}"`），是否做参数数量校验
4. **浮点处理方案**：number.sh 中浮点是否通过外部工具（bc/awk），如何标注
5. **BASH_SOURCE 守卫**：是否在每个 lib 文件底部加入直接执行的使用提示
6. **加载入口**：是否提供 `lib/init.sh` 或 `lib/all.sh` 批量 source 入口
7. **Bash 版本最低要求**：`[[ ]]`、`printf -v`、`declare -n` 等能力的版本边界

### 函数清单（供 Architect 确认接口后交 Implementer 执行）

**string.sh（P0）**
- `enb_string_trim STR` — 去除首尾空白
- `enb_string_ltrim STR` — 去除首部空白
- `enb_string_rtrim STR` — 去除尾部空白
- `enb_string_contains HAYSTACK NEEDLE` — 包含判断
- `enb_string_starts_with STR PREFIX` — 前缀判断
- `enb_string_ends_with STR SUFFIX` — 后缀判断
- `enb_string_length STR` — 字符串长度
- `enb_string_is_empty STR` — 是否为空或纯空白
- `enb_string_upper STR` — 转大写
- `enb_string_lower STR` — 转小写
- `enb_string_replace STR OLD NEW` — 替换首个匹配
- `enb_string_replace_all STR OLD NEW` — 替换所有匹配
- `enb_string_split STR DELIMITER` — 按分隔符拆分，每部分独行输出
- `enb_string_join DELIMITER [ELEMENT...]` — 用分隔符拼接

**number.sh（P0）**
- `enb_number_is_integer VAL`
- `enb_number_is_positive VAL`
- `enb_number_is_negative VAL`
- `enb_number_abs VAL`
- `enb_number_min A B`
- `enb_number_max A B`
- `enb_number_clamp VAL MIN MAX`
- `enb_number_in_range VAL MIN MAX`

**file.sh（P0）**
- `enb_file_exists PATH`
- `enb_file_is_readable PATH`
- `enb_file_is_writable PATH`
- `enb_file_size PATH` — 输出字节数
- `enb_file_is_empty PATH`
- `enb_file_line_count PATH`
- `enb_file_ensure_parent PATH` — 确保父目录存在
- `enb_file_delete PATH`
- `enb_file_copy SRC DST`
- `enb_file_move SRC DST`

**dir.sh（P0）**
- `enb_dir_exists PATH`
- `enb_dir_ensure PATH` — 幂等创建
- `enb_dir_is_empty PATH`
- `enb_dir_list_files PATH [PATTERN]`
- `enb_dir_list_dirs PATH`
- `enb_dir_remove PATH` — 仅删空目录，非空报错

**array.sh（P1）**
- `enb_array_contains ELEMENT [ARRAY_ELEMENTS...]`
- `enb_array_length [ELEMENTS...]`
- `enb_array_dedup [ELEMENTS...]` — 输出去重后每元素一行
- `enb_array_join DELIMITER [ELEMENTS...]`
- `enb_array_reverse [ELEMENTS...]`

**date.sh（P1）**
- `enb_date_now [FORMAT]` — 默认 `%Y-%m-%d`
- `enb_date_format DATE FROM_FMT TO_FMT`
- `enb_date_add_days DATE N`
- `enb_date_diff_days DATE1 DATE2`
- `enb_date_is_valid DATE` — 格式为 `YYYY-MM-DD`
- `enb_date_to_epoch DATE`
- `enb_date_from_epoch EPOCH [FORMAT]`
