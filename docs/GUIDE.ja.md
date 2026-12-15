# ShiftZones 設定ガイド（lcr1017 フォーク）

[English](GUIDE.md) · [中文](GUIDE.zh-CN.md) · **日本語**

[ShiftZones](https://github.com/AndreaGiulianini/shiftzones) のフォークです。PowerToys **FancyZones** の動作を
2 つ Mac に持ち込み、すぐ使えるレイアウトと、AI アシスタントにそのまま渡せる説明（「ゾーンをこう設定して…」）を加えました。

## フォークした理由

Windows の FancyZones に慣れていると、ウィンドウをドラッグして置きたい場所で離すだけ——キーは押さない、という使い方になります。
さらに **4 分割・2 分割・大きなゾーン 1 つ** を同じレイアウトに入れておけば、同じ画面を 4 分割にも、左右・上下の 2 分割にも、
全画面にも使えます。

元の ShiftZones もキーなしでゾーンを表示できますが、ゾーンが重なっているとカーソル下の **一番小さい** ゾーンを常に選ぶため、
半分や全画面のゾーンは選べませんでした。FancyZones はこれを設定項目で解決しており、このフォークはそれを真似ています：

| FancyZones の設定 | ShiftZones（このフォーク） | 設定キー |
| --- | --- | --- |
| *Hold Shift key to activate zones while dragging*（オフ） | Hold to use zones：**No key**。FancyZones と同じく、⇧ Shift を押しながらドラッグすると **スナップせず** に移動 | `activationModifier = off` |
| *When multiple zones overlap* → *Activate the zone whose center is closest to the cursor* | When multiple zones overlap：**closest center**（ほかに *smallest*、*largest*） | `overlapRule = closestCenter` |

「中心が最も近い」ルールは FancyZones の `ZoneSelectClosestCenter` を移植したものです。中心がカーソルに最も近いゾーンを選び、
中心がほぼ同じ（√75 pt 以内）ゾーン同士では小さい方を選びます。既定値は元のまま（Shift でゾーン使用、重なりは最小を選択）です。

## クイックスタート：9 マスプリセット

[`presets/nine-grid.conf`](../presets/nine-grid.conf) は 4 分の 1 × 4 + 左右の半分 + 上下の半分 + 全画面を 1 つのレイヤーに
収めたものです。「中心が最も近い」ルールと組み合わせると中心が 3 × 3 に並ぶので、**離した場所でゾーンが決まります**：

```
┌──────────────┬──────────────┬──────────────┐
│ 左上 ¼       │  上半分       │ 右上 ¼       │
├──────────────┼──────────────┼──────────────┤
│ 左半分       │  全画面       │ 右半分       │
├──────────────┼──────────────┼──────────────┤
│ 左下 ¼       │  下半分       │ 右下 ¼       │
└──────────────┴──────────────┴──────────────┘
```

```bash
git clone https://github.com/lcr1017/shiftzones.git && cd shiftzones
./scripts/build.sh                                   # Command Line Tools が必要
ditto build/ShiftZones.app /Applications/ShiftZones.app
open -a ShiftZones                                   # 求められたら「アクセシビリティ」を許可
./scripts/apply-preset.sh presets/nine-grid.conf     # 全ディスプレイにゾーン + 設定
osascript -e 'quit app "ShiftZones"'; open -a ShiftZones
```

macOS 標準のタイル表示はゾーンと取り合いになるのでオフにします：**システム設定 › デスクトップと Dock › ウインドウ ›
ウインドウを画面の端にドラッグしてタイル表示**（と「メニューバーにドラッグして画面いっぱいに表示」）。

## AI に設定してもらう

このファイルを AI アシスタント（Claude、ChatGPT など）に渡して、やりたいことを伝えてください。例：

- 「このフォークから ShiftZones を入れて、9 マスプリセットにして。」
- 「ウルトラワイドで 25 / 50 / 25 の 3 列と、左右の半分も欲しい。」
- 「⌥ Option を押している間だけゾーンを使い、ウィンドウ間を 8 pt 空けて。」
- 「全画面ゾーンは 2 枚目のレイヤーに置いて ⌘ で切り替えたい。」

**AI への説明：**

1. ゾーンは `~/.config/shiftzones/zones.conf` にあります。ディスプレイごとにセクションがあり、`[名前 · 解像度]` の行、
   `id = …` の行、続いてゾーン 1 つにつき 1 行：`x y 幅 高さ`。単位は **使える画面領域に対する %**（メニューバーと Dock を除く）、
   原点は左上。`#` 以降はコメント、`---` の行で新しいレイヤー。`[…]` と `id` の行はそのままにし、ゾーンの行だけを変更します。
   保存するとアプリが再読み込みし、エラーは行番号付きでメニューに表示されます。
2. 設定は `defaults write com.giulianini.ShiftZones <キー> …`（下表）で変更し、アプリを再起動します：
   `osascript -e 'quit app "ShiftZones"'; open -a ShiftZones`。
3. 同じレイヤーにゾーンが重なっている場合は `overlapRule` を `closestCenter` にします（または別レイヤーに分けます）。
   「中心が最も近い」では、各ゾーンが自分の中心に最も近い領域を受け持つことを確認してください。
4. アプリはアクセシビリティ API でウィンドウを動かします。この許可はユーザー本人が与える必要があります。代わりに許可ダイアログを押さないでください。

| キー | 値 | 既定 | 対応する FancyZones の設定 |
| --- | --- | --- | --- |
| `enabled` | bool | `true` | *Enable FancyZones* |
| `activationModifier` | `off` `shift` `option` `control` `command` | `shift` | *Hold Shift key to activate zones* |
| `overlapRule` | `smallest` `largest` `closestCenter` | `smallest` | *When multiple zones overlap* |
| `spanModifier` | 同上 | `control` | —（FancyZones ではドラッグ中に Ctrl、組み込み） |
| `layerModifier` | 同上 | `command` | —（レイヤーは ShiftZones 独自の機能） |
| `spacing` | ポイント（小数可） | `8` | レイアウトエディタのゾーン間隔 |
| `showOnAllScreens` | bool | `true` | *Show zones on all monitors while dragging* |
| `restoreSizeOnUnsnap` | bool | `true` | *Restore the original size of windows when unsnapping* |
| `restoreWindowsOnReconnect` | bool | `true` | *Keep windows in their zones when the screen resolution or work area changes*（最も近いもの） |

ゾーン用のキーに ⌥ Option は避けてください。macOS 15 以降、ドラッグ中の ⌥ は標準のタイル表示を呼び出します。

## 補足

- 既定のアドホック署名では、再ビルドのたびに macOS が別アプリとして扱います。アクセシビリティの一覧から ShiftZones を削除して
  追加し直すか、`scripts/create-signing-cert.sh` を一度実行してください。
- FancyZones の *Split the overlapped area into multiple activation targets* は未実装です。
