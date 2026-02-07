# 润润要看 - 需求澄清

## Question 1
macOS 的屏保 Wallpaper（即 macOS Sonoma/Sequoia 的航拍屏保视频）启动方式比较特殊。你说的"播放屏保"，是指以下哪种方式？
- A) 直接全屏播放对应的屏保视频文件（最简单，类似视频播放器）
- B) 通过系统设置切换屏保选项后触发系统屏保（需要较多系统权限和自动化）

**Answer:** A


## Question 2
语音识别部分，你倾向于：
- A) 完全离线运行（使用 macOS 内置的 Speech Recognition，免费但识别中英文混合可能不太准）
- B) 可以使用在线 API（如 AWS Transcribe 或其他，识别更准但需要网络和可能的费用）

**Answer:** A


## Question 3
"润润要看"这个唤醒词后面跟的屏保名称，是用中文还是英文说？比如：
- "润润要看 Jack School"（中英混合）
- "润润要看 杰克学校"（纯中文）
- 还是两种都要支持？

**Answer:** 两种都支持


## Question 4
你提到 Underwater 栏目，当只说"润润要看"时显示清单。这个清单：
- A) 只显示 Underwater 栏目的选项就够了？
- B) 还是应该显示所有可用的屏保栏目/选项？

**Answer:** A （第一步实现A即可）


## Question 5
程序运行环境：
- 是在终端命令行运行就行，还是需要一个图形界面窗口？
- 润润自己会说"润润要看"来触发，还是由你来说？

**Answer:** 需要一个图形界面窗口；润润自己会说"润润要看"来触发；


---

## Question 6 [已自动获取]
macOS 版本：26.2 (Build 25C56) - macOS Tahoe
视频路径：`/Library/Application Support/com.apple.idleassetsd/Customer/4KSDR240FPS/`
元数据：`/Library/Application Support/com.apple.idleassetsd/Customer/entries.json`
中英文名称映射已获取，Underwater 栏目共 21 个屏保视频。

**Answer:** 已自动确认，无需回答。


## Question 7
你说"两种都支持"（中英文混合），这意味着需要一个屏保名称的中英文映射表。对于 MVP：
- A) 先只支持英文名称（屏保原始名称），后续再加中文
- B) 必须从一开始就支持中文名称

**Answer:** 从一开始就支持中文名称


## Question 8
图形界面窗口的需求：
- A) 一个始终显示的小窗口（显示状态：监听中/识别中），清单也在这个窗口显示
- B) 窗口平时隐藏/最小化，只在需要显示清单时弹出

**Answer:** A

