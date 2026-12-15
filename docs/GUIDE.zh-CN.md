# ShiftZones 设置指南（lcr1017 fork）

[English](GUIDE.md) · **中文** · [日本語](GUIDE.ja.md)

这是 [ShiftZones](https://github.com/AndreaGiulianini/shiftzones) 的一个 fork，把 PowerToys **FancyZones**
的两个行为搬到了 Mac 上，另外附一套现成的布局，以及一份可以直接丢给 AI 助手的说明（「帮我把分区设成这样……」）。

## 为什么要 fork

用惯了 Windows 上的 FancyZones，习惯是：拖动窗口，在想放的地方松手，结束——不用按任何键。很多人还会把
**四等分、二等分和一个大区**放在同一个布局里，这样同一块屏幕可以四分、左右或上下二分，也可以整屏用。

原版 ShiftZones 本来就能不按键显示分区，但分区重叠时它总是选鼠标下**最小**的那个，于是半屏和全屏区永远选不到。
FancyZones 用一个设置项解决这个问题，这个 fork 照搬了：

| FancyZones 设置 | ShiftZones（本 fork） | 偏好设置键 |
| --- | --- | --- |
| *Hold Shift key to activate zones while dragging*（关） | Hold to use zones：**No key**。和 FancyZones 一样，这时按住 ⇧ Shift 拖动就是**不吸附**的普通移动 | `activationModifier = off` |
| *When multiple zones overlap* → *Activate the zone whose center is closest to the cursor* | When multiple zones overlap：**closest center**（另有 *smallest*、*largest*） | `overlapRule = closestCenter` |

「中心最近」规则移植自 FancyZones 的 `ZoneSelectClosestCenter`：中心离鼠标最近的区胜出；两个区的中心几乎重合
（相距不到 √75 点）时选较小的那个。程序默认值和原版一致（按 Shift 才用分区，重叠时选最小的）。

## 快速上手：九宫格预设

[`presets/nine-grid.conf`](../presets/nine-grid.conf) 包含 4 个四分之一 + 左右两个半屏 + 上下两个半屏 + 全屏，
全在一层里。配合「中心最近」规则，它们的中心正好排成 3 × 3 九宫格，所以**在哪松手就决定用哪个区**：

```
┌──────────────┬──────────────┬──────────────┐
│ 左上 ¼       │  上半屏       │ 右上 ¼       │
├──────────────┼──────────────┼──────────────┤
│ 左半屏       │  全屏         │ 右半屏       │
├──────────────┼──────────────┼──────────────┤
│ 左下 ¼       │  下半屏       │ 右下 ¼       │
└──────────────┴──────────────┴──────────────┘
```

```bash
git clone https://github.com/lcr1017/shiftzones.git && cd shiftzones
./scripts/build.sh                                   # 需要 Command Line Tools
ditto build/ShiftZones.app /Applications/ShiftZones.app
open -a ShiftZones                                   # 按提示给「辅助功能」权限
./scripts/apply-preset.sh presets/nine-grid.conf     # 给每个显示器写分区 + 设偏好
osascript -e 'quit app "ShiftZones"'; open -a ShiftZones
```

再把 macOS 自带的平铺关掉，免得和分区抢窗口：**系统设置 › 桌面与程序坞 › 窗口 › 将窗口拖到屏幕边缘以平铺**
（以及「拖到菜单栏以填满屏幕」）。

## 让 AI 帮你设置

把这个文件交给你的 AI 助手（Claude、ChatGPT……），说出你想要的，比如：

- 「用这个 fork 装 ShiftZones，用九宫格预设。」
- 「带鱼屏上我要 25 / 50 / 25 三列，再加左右两个半屏。」
- 「只有按住 ⌥ Option 时才用分区，窗口之间留 8 点间距。」
- 「把全屏区放到第二层，用 ⌘ 切换过去。」

**给 AI 的说明：**

1. 分区在 `~/.config/shiftzones/zones.conf`。每个显示器一节：一行 `[名称 · 分辨率]`，一行 `id = …`，然后每个区一行：
   `x y 宽 高`，单位是**可用屏幕的百分比**（不含菜单栏和程序坞），原点在左上角。`#` 后面是注释，`---` 开始新的一层。
   `[…]` 和 `id` 两行保持原样，只改分区行。App 存盘即重新加载，有错误会在菜单里显示行号。
2. 偏好设置用 `defaults write com.giulianini.ShiftZones <键> …`（见下表），然后重启 App：
   `osascript -e 'quit app "ShiftZones"'; open -a ShiftZones`。
3. 同一层里有重叠的区，就要把 `overlapRule` 设为 `closestCenter`（或者把它们放到不同的层）。检查布局：用「中心最近」时，
   每个区应该占据离自己中心最近的那块地方。
4. App 通过辅助功能 API 移动窗口：这个权限必须由用户自己给，不要替用户点权限弹窗。

| 键 | 取值 | 默认 | 对应的 FancyZones 设置 |
| --- | --- | --- | --- |
| `enabled` | bool | `true` | *Enable FancyZones* |
| `activationModifier` | `off` `shift` `option` `control` `command` | `shift` | *Hold Shift key to activate zones* |
| `overlapRule` | `smallest` `largest` `closestCenter` | `smallest` | *When multiple zones overlap* |
| `spanModifier` | 同上 | `control` | —（FancyZones 里是拖动时按住 Ctrl，内置） |
| `layerModifier` | 同上 | `command` | —（「层」是 ShiftZones 自己的功能） |
| `spacing` | 点（浮点） | `8` | 布局编辑器里的区间距 |
| `showOnAllScreens` | bool | `true` | *Show zones on all monitors while dragging* |
| `restoreSizeOnUnsnap` | bool | `true` | *Restore the original size of windows when unsnapping* |
| `restoreWindowsOnReconnect` | bool | `true` | *Keep windows in their zones when the screen resolution or work area changes*（最接近的一项） |

分区相关的键不要用 ⌥ Option：macOS 15 起，拖动时按 ⌥ 会触发系统自带的平铺。

## 备注

- 默认是 ad-hoc 签名，每次重新编译 macOS 都会当成新 App：在辅助功能列表里删掉 ShiftZones 再加回来，
  或者运行一次 `scripts/create-signing-cert.sh`。
- FancyZones 的 *Split the overlapped area into multiple activation targets* 没有实现。
