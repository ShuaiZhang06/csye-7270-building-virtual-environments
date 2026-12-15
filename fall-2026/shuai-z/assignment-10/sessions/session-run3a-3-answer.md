Run 3a 完成了。最后一轮重跑里，故意失败的正好是 R2.3 表 "After 3a" 列出的那些，其他测试全部通过。没有提交，也没有开始 3b。

**第 1 步：按键辅助函数。** 五个辅助函数各加了一行 `e.keycode = code`。之后全部重跑，每个计数都和 Run 2b 一样。那一轮的日志已经被最后一轮覆盖：我想先复制保存，但本会话不允许用通配符 `cp`。所以 HANDOFF.md 记下的是我当时用 Grep 读到的计数。

**第 2 步：探针。** 只带 `physical_keycode` 的那项检查现在断言观察到的结果：按钮不触发，焦点也不移动。探针 8 项全过。

**第 3 步：菜单。**
- **改动的文件：** `hud.tscn`、`hud.gd`、`main.gd`。
- **标题菜单：** New journey、Continue（只在列表里有已完成的关卡时显示）、Quit。
- **暂停菜单：** Resume、Restart level、Title、Quit。暂停菜单以 ALWAYS 模式处理，游戏暂停时也能操作。
- **焦点：** ↑/↓ 到两端就停，不循环。
- **其他：** 每个按钮的 `accessibility_name` 和按钮文字一致；`main.gd:143` 已删除。
- **新测试：** 标题菜单 TM1–TM9 全过，暂停菜单 TP1–TP7 全过。
- **.uid：** 导入后，新的 `.gd` 文件都生成了 `.uid`，应该一起提交。

**最后一轮重跑：**

| 测试 | 结果 | 和 R2.3 对比 |
|---|---|---|
| `checks` | 129 PASS、12 FAIL | 正好是 `:1168/:1173/:1222` 加上 9 个跟随失败的断言 |
| `invulnerable_tint_checks` 30/60/144 fps | 各 5 PASS，在 setup 那一步失败 | 一致 |
| `test_run_dust_state` | D1、D12 通过，D2–D11、D13、D14 失败 | 一致 |
| R1 | R1.1–R1.3 失败 | 一致 |
| 其他所有测试 | 全过 | 计数和 Run 2b 相同 |

另外：
- audit 摘要不变；两个开销脚本都在预算内。
- 真实存档文件夹前后对比没有变化（RF3、RF4 通过）；scratch HOME 下也没有任何 `progress.json`（NP2 通过）。
- 日志里没有 `SCRIPT ERROR`、`SHADER ERROR` 这类禁止出现的行。

**还没验证的（详见 HANDOFF.md）：**
- 真正启动游戏时，菜单的样子和焦点。这需要打开窗口，要你亲自检查：`HOME=/Users/eric/csye7270/course-fork/fall-2026/shuai-z/scratch-home godot --path game`。
- Quit 按钮是否真能关掉游戏。按规则，没有测试会触发它。
- 新测试没有做变异测试，所以还没证明它们在游戏出错时真的会失败。
- 最后一轮没有重跑普通形式（真实 HOME）的 `test_user_dir_probe`；它在第 1 步跑过，3 项通过。