# 🐬 润润要看 — 语音识别提示词说明

## contextualStrings 是什么？

`contextualStrings` 是 Apple `SFSpeechAudioBufferRecognitionRequest` 的一个属性，用于向语音识别引擎提供**上下文提示词**。

当识别引擎在多个候选词之间犹豫时（比如"海报群"还是"海豹群"），如果"海豹群"在提示词列表中，引擎会**优先选择它**。

这不是强制匹配，而是提升特定词汇的识别权重，类似于输入法的自定义词库。

## 当前注入的提示词清单

### 唤醒词与控制词（4个）

| 序号 | 提示词 | 用途 |
|------|--------|------|
| 1 | 润润要看 | 完整唤醒词 |
| 2 | 润润 | 部分唤醒词 |
| 3 | 要看 | 部分唤醒词 |
| 4 | 退出 | 语音退出视频播放 |

### 儿童友好别名（50个）

| 屏保 | 润润可以说 |
|------|-----------|
| 座头鲸 | 鲸鱼、大鲸鱼、鲸 |
| 灰礁鲨 | 鲨鱼、大鲨鱼、鲨 |
| 海星 | 星星、海里的星星 |
| 海豹群 | 海豹、小海豹 |
| 梭鱼群 | 梭鱼、小鱼 |
| 隆头鹦嘴鱼 | 鹦鹉鱼、大头鱼 |
| 加州海豚群 | 海豚、小海豚、加州海豚 |
| 加州海藻林 | 海藻、海草、海藻林 |
| 哥斯达黎加海豚群 | 哥斯达黎加海豚 |
| 牛鼻鲼 | 鲼鱼、魔鬼鱼、鳐鱼 |
| 杰克鱼群 | 杰克鱼、杰克 |
| 海藻（深色） | 深色海藻、黑海藻 |
| 帕劳珊瑚（彩色） | 珊瑚、彩色珊瑚、彩珊瑚 |
| 帕劳水母（蓝色） | 蓝水母、蓝色水母 |
| 帕劳水母（深色） | 水母、深色水母、黑水母 |
| 帕劳水母（浅色） | 浅水母、浅色水母、白水母 |
| 俯瞰红海珊瑚 | 红海珊瑚、红珊瑚 |
| 阿拉斯加水母（深色） | 阿拉斯加水母、深色阿拉斯加 |
| 阿拉斯加水母（浅色） | 浅色阿拉斯加 |
| 塔希提岛海岸 | 海岸、塔希提、沙滩 |
| 塔希提岛波浪雾 | 波浪、海浪、浪花 |

### 屏保名称 — 中文（21个）

| 序号 | 中文名称 | 对应英文 |
|------|----------|----------|
| 1 | 阿拉斯加水母（深色） | Alaskan Jellies Dark |
| 2 | 阿拉斯加水母（浅色） | Alaskan Jellies Light |
| 3 | 梭鱼群 | Barracuda Battery |
| 4 | 隆头鹦嘴鱼 | Bumpheads |
| 5 | 加州海豚群 | California Dolphin Pod |
| 6 | 加州海藻林 | California Kelp Forest |
| 7 | 哥斯达黎加海豚群 | Costa Rica Dolphin Pod |
| 8 | 牛鼻鲼 | Cownose Rays |
| 9 | 灰礁鲨 | Gray Reef Sharks |
| 10 | 座头鲸 | Humpback Whale |
| 11 | 杰克鱼群 | Jack School |
| 12 | 海藻（深色） | Kelp Dark |
| 13 | 帕劳珊瑚（彩色） | Palau Coral Colors |
| 14 | 帕劳水母（蓝色） | Palau Jellies Blue |
| 15 | 帕劳水母（深色） | Palau Jellies Dark |
| 16 | 帕劳水母（浅色） | Palau Jellies Light |
| 17 | 俯瞰红海珊瑚 | Red Sea Coral from Above |
| 18 | 海星 | Sea Stars |
| 19 | 海豹群 | Seal Pod |
| 20 | 塔希提岛海岸 | Tahiti Coast |
| 21 | 塔希提岛波浪雾 | Tahiti Waves Mist |

### 屏保名称 — 英文（21个）

| 序号 | 英文名称 |
|------|----------|
| 1 | Alaskan Jellies Dark |
| 2 | Alaskan Jellies Light |
| 3 | Barracuda Battery |
| 4 | Bumpheads |
| 5 | California Dolphin Pod |
| 6 | California Kelp Forest |
| 7 | Costa Rica Dolphin Pod |
| 8 | Cownose Rays |
| 9 | Gray Reef Sharks |
| 10 | Humpback Whale |
| 11 | Jack School |
| 12 | Kelp Dark |
| 13 | Palau Coral Colors |
| 14 | Palau Jellies Blue |
| 15 | Palau Jellies Dark |
| 16 | Palau Jellies Light |
| 17 | Red Sea Coral from Above |
| 18 | Sea Stars |
| 19 | Seal Pod |
| 20 | Tahiti Coast |
| 21 | Tahiti Waves Mist |

## 提示词总数

**共 96 个提示词**（4 个唤醒/控制词 + 50 个儿童别名 + 21 个中文名 + 21 个英文名）

## 匹配策略（五层容错）

程序在识别到文本后，按以下顺序尝试匹配屏保：

| 优先级 | 策略 | 示例 |
|--------|------|------|
| 1 | 精确匹配 | "海豹群" → 海豹群 ✅ |
| 2 | 儿童别名匹配（含拼音） | "鲸鱼" → 座头鲸 ✅ |
| 3 | 包含匹配 | "我想看海豹群啊" → 海豹群 ✅ |
| 4 | 拼音精确匹配 | "海报群"(hai bao qun) → 海豹群(hai bao qun) ✅ |
| 5 | 拼音模糊匹配 | 相似度 > 0.7 时匹配 |

## 对润润的使用建议

1. 说话时**靠近电脑麦克风**，距离 30-50cm 最佳
2. 先说**"润润要看"**，等清单显示后再说屏保名称
3. 可以用简单的词：**"鲸鱼"、"鲨鱼"、"海豚"、"珊瑚"、"水母"**
4. 说屏保名称时**语速稍慢、吐字清晰**
5. 如果一次没识别到，**再说一次**即可，程序会持续监听
6. 说**"退出"**可以停止视频播放，回到清单
