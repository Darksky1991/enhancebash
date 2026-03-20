# Architecture：lib/ 基础工具函数库

> **状态**：已完成，可交付 Implementer  
> **版本**：2026-03-20  
> **依赖 PRD**：`.results/lib-prd.md`

---

## 1. 设计目标

| 目标 | 说明 |
|------|------|
| **零耦合** | 每个 lib 文件可独立 source，互不依赖 |
| **统一契约** | 所有函数使用相同的参数校验、错误、返回码规范 |
| **无全局污染** | 函数内部变量全部用 `local`，不修改任何全局变量 |
| **最小外部依赖** | P0/P1 仅允许 POSIX 标准工具（`stat`、`date`、`wc`、`find`），禁止 Python/Node |
| **可交互调用** | source 后函数名可在 shell 交互模式中直接补全调用，便于调试 |

---

## 2. 模块边界与目录归属

```
lib/
├── init.sh        ← 批量加载入口（P0 + P1 + 可选 P2）
├── string.sh      ← P0：字符串工具
├── number.sh      ← P0：数字工具（仅整数，无浮点）
├── file.sh        ← P0：文件操作工具
├── dir.sh         ← P0：目录操作工具
├── array.sh       ← P1：数组工具
├── date.sh        ← P1：日期工具（Linux-only，依赖 GNU date -d）
├── log.sh         ← P2：分级日志（预留，非本次实现范围）
├── mail.sh        ← P2：邮件发送（预留）
├── db.sh          ← P2：数据库访问（预留）
└── holiday.sh     ← P2：节假日判断（预留）
```

### 各文件职责边界

| 文件 | 允许使用的外部命令 | 禁止事项 |
|------|------|------|
| `string.sh` | 无（纯 bash 内建） | 不依赖任何其他 lib 文件 |
| `number.sh` | 无（纯 bash 内建） | 不依赖任何其他 lib 文件 |
| `file.sh` | `stat -c`、`cp`、`mv`、`rm`、`wc -l`、`mkdir` | 不依赖任何其他 lib 文件 |
| `dir.sh` | `mkdir -p`、`rmdir`、`find`、`ls` | 不依赖任何其他 lib 文件 |
| `array.sh` | 无（纯 bash 内建） | 不依赖任何其他 lib 文件 |
| `date.sh` | `date`（GNU date，Linux 专用） | 不依赖任何其他 lib 文件 |
| `init.sh` | 无 | 只做 source，不定义任何函数 |

---

## 3. 统一契约规范

### 3.1 函数命名

```
public:   enb_<namespace>_<action>       如 enb_string_trim
private:  __enb_<namespace>_<action>     如 __enb_date_parse_ymd
file-var: _enb_<namespace>_<name>        如 _enb_lib_dir（仅 init.sh）
```

### 3.2 参数校验模式

每个函数开头必须校验参数数量，不足则：

```bash
echo "enb_xxx_yyy: requires N argument(s), got $#" >&2
return 1
```

### 3.3 返回码语义

| 返回码 | 含义 |
|--------|------|
| `0` | 成功 / 条件为真 |
| `1` | 失败 / 条件为假 / 参数无效 / 执行出错 |

P0/P1 阶段只使用 0 和 1，不扩展其他码。

### 3.4 stdout / stderr 分工

| 函数类型 | stdout | stderr |
|----------|--------|--------|
| **判断型**（is_*, exists, contains） | 无输出 | 仅在参数错误时有输出 |
| **计算型**（trim, size, join, add_days） | 计算结果 | 仅在出错时有输出 |
| **操作型**（ensure, delete, copy） | 无输出 | 仅在出错时有输出 |

计算结果通过 `printf '%s\n'` 输出（避免 `echo` 的 `-e` 歧义）。

### 3.5 文件头模板

每个 lib 文件统一以如下格式开头：

```bash
# lib/<name>.sh — <描述>
#
# Usage: source this file; do not execute directly.
#   source /path/to/lib/<name>.sh
#
# Public functions:
#   enb_<ns>_<fn1> ARG1 [ARG2]  — 描述
#   enb_<ns>_<fn2> ARG1          — 描述
```

### 3.6 BASH_SOURCE 守卫（每个 lib 文件结尾）

```bash
# Prevent direct execution
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "$(basename "${BASH_SOURCE[0]}"): this file must be sourced, not executed." >&2
    echo "  source ${BASH_SOURCE[0]}" >&2
    exit 1
fi
```

> `exit 1` 在此处允许使用，因为守卫只在直接执行（非 source）时生效。

### 3.7 Bash 版本要求

**最低要求：Bash 4.2+**

| 特性 | 最低版本 | 用途 |
|------|----------|------|
| `${var,,}` / `${var^^}` | 4.0 | string: upper/lower |
| `[[ =~ ]]` | 3.2 | number: is_integer |
| `printf '%s\n'` | 内建 | 所有文件 |
| `declare -a` | 3.0 | array |
| `printf '%(%Y-%m-%d)T'` | 4.2 | date: 可替代 date 命令（可选） |

---

## 4. 接口契约（函数签名）

### 4.1 `lib/string.sh`

> Namespace: `string` | 外部依赖: 无 | Bash: 4.0+

| 函数 | 参数 | stdout | 返回码 | 说明 |
|------|------|--------|--------|------|
| `enb_string_trim STR` | 1 | 去首尾空白后的字符串 | 0 | STR 必须传入（含空串）|
| `enb_string_ltrim STR` | 1 | 去首部空白后的字符串 | 0 | |
| `enb_string_rtrim STR` | 1 | 去尾部空白后的字符串 | 0 | |
| `enb_string_contains HAYSTACK NEEDLE` | 2 | 无 | 0=含，1=不含 | NEEDLE 可为空（空串永远被包含）|
| `enb_string_starts_with STR PREFIX` | 2 | 无 | 0=是，1=否 | PREFIX 为空永远成立 |
| `enb_string_ends_with STR SUFFIX` | 2 | 无 | 0=是，1=否 | SUFFIX 为空永远成立 |
| `enb_string_length STR` | 1 | 整数长度 | 0 | 空串输出 0 |
| `enb_string_is_empty STR` | 1 | 无 | 0=空或全空白，1=非空 | 必须传 1 个参数（含空串）|
| `enb_string_upper STR` | 1 | 大写字符串 | 0 | |
| `enb_string_lower STR` | 1 | 小写字符串 | 0 | |
| `enb_string_replace STR OLD NEW` | 3 | 替换首个 OLD 后的字符串 | 0 | OLD 未找到时原样输出 |
| `enb_string_replace_all STR OLD NEW` | 3 | 替换全部 OLD 后的字符串 | 0 | |
| `enb_string_split STR DELIMITER` | 2 | 每个分段独行输出 | 0=成功，1=DELIMITER为空 | 支持多字符分隔符 |
| `enb_string_join DELIMITER [ELEM...]` | 1+ | 用 DELIMITER 拼接 ELEM | 0 | 0 个 ELEM 时输出空行 |

**实现约束**：
- `trim` 系列使用 bash 参数展开 `${var#"${var%%[! ]*}"}` 模式（纯内建，无正则）
- `upper/lower` 使用 `${var^^}` / `${var,,}`（Bash 4.0+）
- `replace/replace_all` 使用 `${str/old/new}` / `${str//old/new}`
- `split` 使用 `printf '%s\n'` + `${str//"$delim"/$'\n'}` 展开

---

### 4.2 `lib/number.sh`

> Namespace: `number` | 外部依赖: 无 | Bash: 3.2+  
> **P0 阶段仅支持整数**，浮点不在本次实现范围内。

| 函数 | 参数 | stdout | 返回码 | 说明 |
|------|------|--------|--------|------|
| `enb_number_is_integer VAL` | 1 | 无 | 0=是整数，1=否 | 允许负号前缀 `-` |
| `enb_number_is_positive VAL` | 1 | 无 | 0=正整数，1=否 | 0 不是正数 |
| `enb_number_is_negative VAL` | 1 | 无 | 0=负整数，1=否 | 0 不是负数 |
| `enb_number_abs VAL` | 1 | 绝对值整数 | 0=成功，1=非整数 | |
| `enb_number_min A B` | 2 | 较小值 | 0=成功，1=非整数 | |
| `enb_number_max A B` | 2 | 较大值 | 0=成功，1=非整数 | |
| `enb_number_clamp VAL MIN MAX` | 3 | 约束后的值 | 0=成功，1=非整数或MIN>MAX | |
| `enb_number_in_range VAL MIN MAX` | 3 | 无 | 0=在范围内，1=不在 | 闭区间 [MIN, MAX] |

**实现约束**：
- 整数判断：`[[ "$val" =~ ^-?[0-9]+$ ]]`
- 算术运算：`(( ))` 内建，不使用 `bc`
- `clamp`：若 MIN > MAX，stderr 报错 + return 1

---

### 4.3 `lib/file.sh`

> Namespace: `file` | 外部依赖: `stat`（GNU，Linux）、`cp`、`mv`、`rm`、`wc`、`mkdir`  
> **平台限制**：`stat -c '%s'` 为 GNU stat，macOS 需改用 `stat -f '%z'`（P0 不处理此差异）

| 函数 | 参数 | stdout | 返回码 | 说明 |
|------|------|--------|--------|------|
| `enb_file_exists PATH` | 1 | 无 | 0=存在（正则文件），1=否 | 使用 `[[ -f ]]` |
| `enb_file_is_readable PATH` | 1 | 无 | 0=存在且可读，1=否 | 使用 `[[ -f && -r ]]` |
| `enb_file_is_writable PATH` | 1 | 无 | 0=存在且可写，1=否 | 使用 `[[ -f && -w ]]` |
| `enb_file_size PATH` | 1 | 字节数（整数） | 0=成功，1=文件不存在 | `stat -c '%s'` |
| `enb_file_is_empty PATH` | 1 | 无 | 0=存在且大小为0，1=否 | 使用 `[[ -f && ! -s ]]` |
| `enb_file_line_count PATH` | 1 | 行数（整数） | 0=成功，1=不可读 | `wc -l < FILE` |
| `enb_file_ensure_parent PATH` | 1 | 无 | 0=父目录存在或已创建，1=失败 | `mkdir -p "$(dirname ...)"` |
| `enb_file_delete PATH` | 1 | 无 | 0=成功，1=失败或不是文件 | 限定 `[[ -f ]]` 防误删 |
| `enb_file_copy SRC DST` | 2 | 无 | 0=成功，1=SRC不可读或复制失败 | DST 父目录须已存在，调用方负责 |
| `enb_file_move SRC DST` | 2 | 无 | 0=成功，1=失败 | DST 父目录须已存在，调用方负责 |

**安全约束**：
- `enb_file_delete` 必须先校验 `[[ -f "$path" ]]`，拒绝删除目录或特殊文件
- `enb_file_copy` / `enb_file_move` 不自动创建 DST 父目录（单一职责）

---

### 4.4 `lib/dir.sh`

> Namespace: `dir` | 外部依赖: `mkdir`、`rmdir`、`find`

| 函数 | 参数 | stdout | 返回码 | 说明 |
|------|------|--------|--------|------|
| `enb_dir_exists PATH` | 1 | 无 | 0=是目录，1=否 | 使用 `[[ -d ]]` |
| `enb_dir_ensure PATH` | 1 | 无 | 0=已存在或已创建，1=创建失败 | `mkdir -p`，幂等 |
| `enb_dir_is_empty PATH` | 1 | 无 | 0=是空目录，1=非空或不存在 | `find "$path" -maxdepth 1 -mindepth 1` |
| `enb_dir_list_files PATH [PATTERN]` | 1-2 | 文件路径，每项一行 | 0=成功（含无文件），1=目录不存在 | PATTERN 默认 `*`，非递归 |
| `enb_dir_list_dirs PATH` | 1 | 子目录路径，每项一行 | 0=成功（含无子目录），1=目录不存在 | 非递归 |
| `enb_dir_remove PATH` | 1 | 无 | 0=成功，1=非空/不存在/非目录 | 使用 `rmdir`（不递归）|

**安全约束**：
- `enb_dir_remove` 使用 `rmdir`，天然拒绝非空目录，不提供 `--recursive` 选项（防止误操作）
- `enb_dir_ensure` 必须使用 `mkdir -p`，不判断中间路径权限

---

### 4.5 `lib/array.sh`

> Namespace: `array` | 外部依赖: 无 | Bash: 3.0+  
> **设计决策**：函数通过位置参数接收数组元素，不通过 nameref/间接展开，避免版本兼容问题。  
> 调用惯例：`enb_array_contains "x" "${myarr[@]}"`

| 函数 | 参数 | stdout | 返回码 | 说明 |
|------|------|--------|--------|------|
| `enb_array_contains ELEMENT [ELEM...]` | 1+ | 无 | 0=包含，1=不包含 | 第1参数为目标，其余为数组 |
| `enb_array_length [ELEM...]` | 0+ | 元素个数（整数） | 0 | 空参数时输出 0 |
| `enb_array_dedup [ELEM...]` | 0+ | 去重后每项一行 | 0 | 保序，保留首次出现 |
| `enb_array_join DELIMITER [ELEM...]` | 1+ | 拼接字符串 | 0 | 0个ELEM时输出空行 |
| `enb_array_reverse [ELEM...]` | 0+ | 倒序每项一行 | 0 | |

---

### 4.6 `lib/date.sh`

> Namespace: `date` | 外部依赖: `date`（GNU date，Linux）  
> **平台限制**：使用 `date -d` 语法，macOS 的 `date -v` 不兼容，P1 不处理此差异  
> **日期格式**：输入/输出统一为 `YYYY-MM-DD`（ISO 8601）  

| 函数 | 参数 | stdout | 返回码 | 说明 |
|------|------|--------|--------|------|
| `enb_date_now [FORMAT]` | 0-1 | 当前日期 | 0 | FORMAT 为 strftime，默认 `%Y-%m-%d` |
| `enb_date_format DATE [FORMAT]` | 1-2 | 格式化日期 | 0=成功，1=DATE无效 | DATE 输入须为 `YYYY-MM-DD` |
| `enb_date_add_days DATE N` | 2 | 结果日期 `YYYY-MM-DD` | 0=成功，1=无效 | N 可为负数 |
| `enb_date_diff_days DATE1 DATE2` | 2 | 整数（DATE2 - DATE1 天数，有符号） | 0=成功，1=无效 | 正值表示 DATE2 更晚 |
| `enb_date_is_valid DATE` | 1 | 无 | 0=合法日历日期，1=否 | 必须通过 `date` 二次验证（如拒绝 2026-02-30）|
| `enb_date_to_epoch DATE` | 1 | Unix 时间戳（秒） | 0=成功，1=无效 | `date -d DATE +%s` |
| `enb_date_from_epoch EPOCH [FORMAT]` | 1-2 | 格式化日期 | 0=成功，1=EPOCH非整数 | FORMAT 默认 `%Y-%m-%d` |

**私有辅助函数**：

```bash
# __enb_date_validate DATE — 内部校验，校验 YYYY-MM-DD 格式并通过 date 命令验证日历合法性
# 返回 0=合法，1=非法
```

---

### 4.7 `lib/init.sh`

批量加载入口，不定义任何函数，不产生任何 stdout 输出。

```bash
# lib/init.sh — Load all enhancebash lib modules
#
# Usage: source /path/to/lib/init.sh
_enb_lib_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# P0（必选）
source "${_enb_lib_dir}/string.sh"
source "${_enb_lib_dir}/number.sh"
source "${_enb_lib_dir}/file.sh"
source "${_enb_lib_dir}/dir.sh"

# P1（可选，存在时加载）
[[ -f "${_enb_lib_dir}/array.sh" ]] && source "${_enb_lib_dir}/array.sh"
[[ -f "${_enb_lib_dir}/date.sh" ]]  && source "${_enb_lib_dir}/date.sh"

# P2（可选，存在时加载）
[[ -f "${_enb_lib_dir}/log.sh" ]]   && source "${_enb_lib_dir}/log.sh"

unset _enb_lib_dir
```

---

## 5. 依赖关系与禁止事项

### 依赖图

```
调用方（jobs/、modules/、交互 shell）
         │
         ▼
    lib/init.sh  ────────────► 按序 source 各 lib 文件
         │
    ┌────┴────────────────────────────────────┐
    │                                         │
 string.sh  number.sh  file.sh  dir.sh   array.sh  date.sh
    │           │         │       │          │         │
   (无)        (无)      stat   mkdir       (无)     GNU date
```

### 强制禁止（Implementer 必须遵守）

1. **lib 文件之间禁止 `source` 依赖**：任意 `lib/*.sh` 不得 source 其他 `lib/*.sh`
2. **禁止在函数体外执行任何语句**：仅允许函数定义和文件末尾的 BASH_SOURCE 守卫
3. **禁止 `exit`**：函数内部一律 `return 1`；唯一例外是 BASH_SOURCE 守卫（末尾）
4. **禁止 `set -euo pipefail`**：不在 lib 文件中设置 shell 选项
5. **禁止修改全局变量**：函数内部变量必须用 `local` 声明；P2 的 `log.sh` 读取 `ENB_LOG_LEVEL` 但不修改
6. **禁止 `echo` 输出结果**：使用 `printf '%s\n'` 避免 `echo -e` / `echo -n` 跨平台歧义
7. **禁止引入 Python/Node/Ruby** 等非 POSIX 外部工具（P0/P1 阶段）

---

## 6. 兼容性与约束说明

| 项目 | 约束 | 说明 |
|------|------|------|
| Bash 版本 | ≥ 4.2 | `${var,,}`/`${var^^}` 需 4.0+，`printf '%(%T)T'` 需 4.2+ |
| 操作系统 | Linux（主目标） | `stat -c`、`date -d` 为 GNU 实现，macOS 不兼容 |
| `file.sh` stat | GNU stat | macOS 需替换为 `stat -f '%z'`，P0 不处理这一差异 |
| `date.sh` | GNU date | macOS 需替换为 `date -v`，P1 不处理这一差异 |
| 数组传参 | 位置参数展开 | 调用方须用 `"${arr[@]}"` 展开；函数内不使用 nameref |
| 空字符串参数 | 合法输入 | 函数须区分「0个参数」与「1个空字符串参数」 |

---

## 7. 交接给 Implementer 的实现任务清单

### P0 任务（优先实现）

- [ ] **TASK-L01**：实现 `lib/string.sh`（14 个函数）
  - 文件头注释 + 函数列表
  - 全部函数按上表契约实现
  - 文件末尾 BASH_SOURCE 守卫
  - `bash -n lib/string.sh` 无错误验证

- [ ] **TASK-L02**：实现 `lib/number.sh`（8 个函数）
  - 整数判断统一使用 `[[ "$val" =~ ^-?[0-9]+$ ]]`
  - `clamp` 须校验 MIN ≤ MAX

- [ ] **TASK-L03**：实现 `lib/file.sh`（10 个函数）
  - `file_delete` 必须先 `[[ -f ]]` 再 `rm`
  - `file_copy/move` 不自动建父目录

- [ ] **TASK-L04**：实现 `lib/dir.sh`（6 个函数）
  - `dir_remove` 使用 `rmdir`（非 `rm -rf`）

- [ ] **TASK-L05**：实现 `lib/init.sh`（批量加载）
  - P1/P2 文件存在时才 source，缺失不报错

### P1 任务（P0 完成后跟进）

- [ ] **TASK-L06**：实现 `lib/array.sh`（5 个函数）
  - 数组元素通过位置参数传入，不使用 nameref

- [ ] **TASK-L07**：实现 `lib/date.sh`（7 个函数 + 1 个私有辅助）
  - `is_valid` 须通过 `date -d` 二次验证（拒绝 02-30 等无效日）
  - 文档中明确标注 Linux-only

### 通用验收要求（每个文件提交前检查）

- `bash -n lib/xxx.sh` 无语法错误
- `source lib/xxx.sh` 无 stdout 输出
- `grep -n 'exit ' lib/xxx.sh` 仅在 BASH_SOURCE 守卫处有匹配
- 所有函数体内变量均有 `local` 声明
- `printf` 替代 `echo` 输出结果
