# NANACA†CRASH!! — 原版移植

<p align="center">
  <img src="nanaca-crash.webp" alt="NANACA†CRASH!!">
</p>

[English](README.md) · [Français](README.fr.md) · [日本語](README.jp.md) · 简体中文

原版 **NANACA†CRASH!!** 的非官方 Windows / Linux 移植，根据反编译的代码用 Rust 编写，共两个版本：**Flash 1.10** 版和 **Android 1.2.0** 版。目标是与原版玩起来完全一致，连 bug 也保留。

> [!IMPORTANT]
> 本仓库及其发布版本**不包含任何受版权保护的文件**：既没有游戏素材，也没有原版代码。你需要自备原版游戏：游戏显示和播放的一切内容都从中读取。

每个移植版都会读取你放在其可执行文件旁边的原版游戏文件，并在启动前校验其 CRC32。文件也可以放在别处：在存档文件的 `"assets"` → `"path"` 中填写它的路径（或其所在文件夹）；相对路径以可执行文件所在位置为起点。校验通过后，之后会根据文件的大小和日期识别它（`"assets"` → `"checked"`）。

存档在 Windows 上保存到 `Documents\My Games`（即 Windows 所认定的“文档”文件夹，移动过或同步的也可以），在 Linux 上保存到 `~/.local/share`。如果在可执行文件旁边放一个 `portable.txt` 文件，存档会改为保存到可执行文件旁边的 `saves` 文件夹中。

## Flash 1.10

- 所需文件：NANACA†CRASH!! 1.10 的原版 SWF（CRC32 `53A65665`），文件名任意，只要以 `.swf` 结尾即可。
- 将其放在 `nanaca_crash_flash.exe`（Linux 上为 `nanaca_crash_flash`）旁边，然后运行该程序。
- 与原版一样用鼠标游玩（舞台 700 × 400，30 fps），也可以用手柄：十字键或左摇杆选择按钮，A 点击（未选中按钮时：用于发射槽和攻击的点击），B 关闭 HOW TO PLAY，Start 暂停，Start + Select 退出。
- Alt+Enter 或 F11：无边框全屏。
- 存档文件：Windows 上为 `Documents\My Games\Nanaca Crash\flash_save.json`，Linux 上为 `~/.local/share/Nanaca Crash/flash_save.json`。

## Android 1.2.0

- 所需文件：NANACA†CRASH!! 1.2.0 的 APK（CRC32 `BCBAB1C3`），文件名任意，只要以 `.apk` 结尾即可。
- 将其放在 `nanaca_crash_android.exe`（Linux 上为 `nanaca_crash_android`）旁边，然后运行该程序。
- 用鼠标代替触摸，或用键盘、手柄游玩：十字键、摇杆或方向键选择按钮，A 或 Enter 触摸该按钮（未选中按钮时：用于蓄力槽和攻击的触摸），B 或 Escape 相当于 Android 的返回键，Start 暂停，Start + Select 退出。
- Alt+Enter 或 F11：无边框全屏。
- 应用内购买已全部解锁；广告、Kamcord、Twitter、商店和 Google Play 均已移除。成就保存在存档文件中，与登录账号时相同。
- 存档文件：Windows 上为 `Documents\My Games\Nanaca Crash\android_save.json`，Linux 上为 `~/.local/share/Nanaca Crash/android_save.json`。图库中的壁纸保存到 `Pictures\Nanaca Crash Android`。

### 有意保留未修正的游戏 bug

为了忠于原版，以下 bug 予以保留：

- 在比 16:9 更窄的屏幕上（竖屏），七香撞向太一时会越过他：七香在开局和空中攻击时的位置是固定的（距左边缘约 240 点），而太一位于屏幕中央。在 16:9 及更宽的屏幕上则能正常撞到。
- 部分字体的颜色会随关卡变化，另一些则不会。
- 开场撞击结束时，太一会向上瞬移约 26 点：撞击把他放在其身高一半的高度，而飞行从他的发射高度（0.75 m）开始。
- 背景：有些元素位于前方，滚动却比它所遮挡的东西更慢，看起来像在更远处。海滩上的小岛从海的前方经过，滚动速度却只有海的六分之一；在上学路上，神社从最远的森林前方经过却比它更慢，路人从近处的森林前方经过也比它更慢。
- 背景：有些行会丢掉最后一张图，它停在原地不动（夏季的第 8 张“shorefront”、烟花关卡的第 9 张“n_woods0”和第 8 张“n_woods1”、夜晚的第 6 座远山）。
- 角色动画（Cocos2d-x）：在一个动作的最后一帧，本应变为不可见的骨骼会多保留一步上一帧的透明度（例如雾的“BOOST”，不透明度仍为 17 % 而不是 0）：在没有颜色的关键帧区段上，Cocos 不会更新颜色。
- 被超过的角色：他们离开比赛（并回到队列）的距离取决于屏幕宽度，因为它是根据角色在屏幕上的位置计算的。
- 速度成就（100 km/h 和 300 km/h）：速度每五帧才检查一次，而且在必杀技和滑翔期间（速度被隐藏时）不检查：两次检查之间的速度峰值可能不被计入。
- 海滩的棕榈树：它们的高度偏移来自代码中的编号（3、−4、4、−4、4、−5、5……沿着这一行越来越分散）；由于这一行每四棵棕榈树循环一次，每次循环时都会有一棵棕榈树跳动一个点。
- 开局和见里的必杀技：黄色闪光不是与光线同时开始，而是等待 0.66 秒后闪烁两次（动作数组被重复使用）。
- 连击：每次连击都会多创建一个“COMBO”文字，它既不显示也不会被删除。
- 当角色接住太一时，太一会以水平姿态飞出（旋转角度读自错误的图层），而不是从被接住时的角度飞出。
- 在雾和美希的必杀技之后，速度计会一直隐藏（“---.--”），直到冬子或见里的下一次必杀技。
- CHARGE 再发射后的 DOUBLE 力场：DOUBLE 的绿色闪光停留在低 10 点的位置，也就是再发射的橙色闪光留给它的位置（两者使用同一张图片，而它的位置从未被重置）。
- 美希的普通攻击：她用记忆中的冲力击打（开始时为 70° 方向 11 m/s），而由她收尾的 COMBO 结束时，这一冲力会被 COMBO 再发射的冲力（45° 方向 24 m/s）取代，并持续到本局结束：她的普通攻击在毫无提示的情况下变得强了一倍、角度也更低。代码相同的雾会在每次击打前重设自己的冲力（45° 方向 10 m/s）；美希则少了这一行。

## 校验文件

CRC32 可以判断文件是否为正确的版本。可以用 7-Zip（右键 > CRC SHA > CRC-32）或 Python 校验：

```
python Tools/crc32.py <文件>
```

## 构建

需要：[Rust](https://rustup.rs)（stable）。

### Windows

```
build.bat
```

以 release 模式构建两个移植版，并生成可直接分发的压缩包（仅含可执行文件，不含游戏文件）：`target\Nanaca.Crash.Flash.Windows.zip`、`target\Nanaca.Crash.Android.Windows.zip`，以及包含两个可执行文件的 `target\Nanaca.Crash.All.Windows.zip`。

### Linux

还需要 `pkg-config` 和 ALSA 头文件（Ubuntu 上：`sudo apt install pkg-config libasound2-dev`）。在 Linux 上：

```
./build.sh
```

在 Windows 上，`build_linux.bat` 会在 WSL（Ubuntu）中完成同样的工作。压缩包生成在 `target/` 中：`Nanaca.Crash.Flash.Linux.tar.gz`、`Nanaca.Crash.Android.Linux.tar.gz`，以及包含两者的 `Nanaca.Crash.All.Linux.tar.gz`。

## 目录结构

| 文件夹 | 内容 |
|---|---|
| `Nanaca-Crash-Flash/` | Flash 1.10 版的移植 |
| `Nanaca-Crash-Android/` | Android 1.2.0 版的移植 |
| `Tools/` | 研究原版所用的工具：校验、从 APK 中提取、用 FFDec（Flash）和 Ghidra（Android）反编译（见 `Tools/README.md`） |
| `docs/` | 对游戏的研究（法语）：Android 版（[android.md](docs/android.md)） |
| `decompiled/` | 反编译得到的原版代码，供移植时参考阅读（不纳入 git，由 `Tools/Flash/decompile.bat` 和 `Tools/Android/decompile.bat` 生成） |

## 致谢

NANACA†CRASH!! 是《CROSS†CHANNEL》（FlyingShine / WillPlus，剧本：田中罗密欧）的同人游戏。游戏设计与原版 Flash 版由 Takahiro Narumiya 制作；iOS / Android 版由 WillPlus 制作。游戏、角色及素材的一切权利归各自的权利人所有。这些移植为非官方作品，与权利人无任何关联。

## 许可证

Copyright (C) 2026 Nyaldee. 以 [GNU General Public License v3.0](LICENSE) 授权，全文见 `LICENSE` 文件。

Anthropic 的 AI [Claude](https://claude.com) 参与了本项目代码的编写。
