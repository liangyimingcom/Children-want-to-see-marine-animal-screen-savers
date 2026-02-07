import AppKit
import AVKit
import Speech

// MARK: - Data

struct Wallpaper: Codable { let en: String; let zh: String; let file: String }

func loadWallpapers() -> [Wallpaper] {
    let url = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
        .appendingPathComponent("underwater.json")
    guard let data = try? Data(contentsOf: url),
          let list = try? JSONDecoder().decode([Wallpaper].self, from: data) else { return [] }
    return list
}

// MARK: - Child-friendly aliases

let childAliases: [String: [String]] = [
    "座头鲸": ["鲸鱼", "大鲸鱼", "鲸"],
    "灰礁鲨": ["鲨鱼", "大鲨鱼", "鲨"],
    "海星": ["星星", "海里的星星"],
    "海豹群": ["海豹", "小海豹"],
    "梭鱼群": ["梭鱼", "小鱼"],
    "隆头鹦嘴鱼": ["鹦鹉鱼", "大头鱼"],
    "加州海豚群": ["海豚", "小海豚", "加州海豚"],
    "加州海藻林": ["海藻", "海草", "海藻林"],
    "哥斯达黎加海豚群": ["哥斯达黎加海豚"],
    "牛鼻鲼": ["鲼鱼", "魔鬼鱼", "鳐鱼"],
    "杰克鱼群": ["杰克鱼", "杰克"],
    "海藻（深色）": ["深色海藻", "黑海藻"],
    "帕劳珊瑚（彩色）": ["珊瑚", "彩色珊瑚", "彩珊瑚"],
    "帕劳水母（蓝色）": ["蓝水母", "蓝色水母"],
    "帕劳水母（深色）": ["水母", "深色水母", "黑水母"],
    "帕劳水母（浅色）": ["浅水母", "浅色水母", "白水母"],
    "俯瞰红海珊瑚": ["红海珊瑚", "红珊瑚"],
    "阿拉斯加水母（深色）": ["阿拉斯加水母", "深色阿拉斯加"],
    "阿拉斯加水母（浅色）": ["浅色阿拉斯加"],
    "塔希提岛海岸": ["海岸", "塔希提", "沙滩"],
    "塔希提岛波浪雾": ["波浪", "海浪", "浪花"],
]

// MARK: - Pinyin

func toPinyin(_ s: String) -> String {
    let m = NSMutableString(string: s) as CFMutableString
    CFStringTransform(m, nil, kCFStringTransformToLatin, false)
    CFStringTransform(m, nil, kCFStringTransformStripDiacritics, false)
    return (m as String).lowercased()
}

// MARK: - Video Player

class VideoPlayer {
    var window: NSWindow?
    var player: AVPlayer?
    var loopObserver: Any?
    var keyMonitor: Any?

    func play(_ path: String, onStop: @escaping () -> Void) {
        stop()
        guard FileManager.default.fileExists(atPath: path) else { return }
        player = AVPlayer(url: URL(fileURLWithPath: path))
        let screen = NSScreen.main!
        window = NSWindow(contentRect: screen.frame, styleMask: [.borderless],
                          backing: .buffered, defer: false)
        window!.level = .screenSaver
        window!.backgroundColor = .black
        let pv = AVPlayerView(frame: NSRect(origin: .zero, size: screen.frame.size))
        pv.player = player; pv.controlsStyle = .none
        window!.contentView = pv
        window!.makeKeyAndOrderFront(nil)
        loopObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: player!.currentItem, queue: .main
        ) { [weak self] _ in self?.player?.seek(to: .zero); self?.player?.play() }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 || event.keyCode == 49 { self?.stop(); onStop(); return nil }
            return event
        }
        player!.play()
    }

    func stop() {
        if let o = loopObserver { NotificationCenter.default.removeObserver(o); loopObserver = nil }
        if let m = keyMonitor { NSEvent.removeMonitor(m); keyMonitor = nil }
        player?.pause(); player = nil
        window?.orderOut(nil); window = nil
    }
}

// MARK: - App

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusWindow: NSWindow!
    var statusLabel: NSTextField!
    var recLabel: NSTextField!
    var overlayWindow: NSWindow!  // 悬浮在视频上方的识别文字
    var overlayLabel: NSTextField!
    var listView: NSScrollView?
    var video = VideoPlayer()
    var wallpapers: [Wallpaper] = []
    var currentlyPlaying: String? = nil  // 当前播放的视频路径

    var recognizer: SFSpeechRecognizer?
    var audioEngine = AVAudioEngine()
    var task: SFSpeechRecognitionTask?
    var request: SFSpeechAudioBufferRecognitionRequest?
    var silenceTimer: Timer?
    var isRestarting = false
    var lastProcessedText = ""

    func applicationDidFinishLaunching(_ n: Notification) {
        wallpapers = loadWallpapers()
        print("📦 \(wallpapers.count) 个屏保")
        setupUI()
        SFSpeechRecognizer.requestAuthorization { s in
            DispatchQueue.main.async {
                if s == .authorized { self.startListening() }
                else { self.setStatus("❌ 语音权限被拒绝") }
            }
        }
    }

    func setupUI() {
        let sf = NSScreen.main!.frame
        // 全屏窗口
        statusWindow = NSWindow(contentRect: sf,
                                styleMask: [.borderless],
                                backing: .buffered, defer: false)
        statusWindow.title = "🐬🐠 润润要看 🦈🐙"; statusWindow.level = .floating
        statusWindow.isReleasedWhenClosed = false
        statusWindow.backgroundColor = NSColor(red: 0.05, green: 0.15, blue: 0.35, alpha: 1.0)

        let c = NSView(frame: NSRect(x: 0, y: 0, width: sf.width, height: sf.height))
        statusWindow.contentView = c

        statusLabel = NSTextField(labelWithString: "⏳ 初始化...")
        statusLabel.frame = NSRect(x: 30, y: sf.height - 80, width: sf.width - 60, height: 60)
        statusLabel.font = .systemFont(ofSize: 42, weight: .bold)
        statusLabel.textColor = .white
        statusLabel.backgroundColor = .clear
        statusLabel.alignment = .center
        c.addSubview(statusLabel)

        recLabel = NSTextField(labelWithString: "")
        recLabel.frame = NSRect(x: 30, y: sf.height - 130, width: sf.width - 60, height: 45)
        recLabel.font = .systemFont(ofSize: 36)
        recLabel.textColor = NSColor(white: 1.0, alpha: 0.6)
        recLabel.backgroundColor = .clear
        recLabel.alignment = .center
        c.addSubview(recLabel)

        let quitBtn = NSButton(title: "❌ 退出程序", target: self, action: #selector(quitApp))
        quitBtn.frame = NSRect(x: sf.width - 150, y: sf.height - 60, width: 120, height: 40)
        quitBtn.bezelStyle = .rounded
        quitBtn.font = .systemFont(ofSize: 16, weight: .medium)
        c.addSubview(quitBtn)

        statusWindow.makeKeyAndOrderFront(nil)

        // 悬浮识别文字窗口（始终显示在最上层，包括视频播放时）
        let overlayH: CGFloat = 60
        overlayWindow = NSWindow(contentRect: NSRect(x: 0, y: 20, width: sf.width, height: overlayH),
                                 styleMask: [.borderless], backing: .buffered, defer: false)
        overlayWindow.level = NSWindow.Level(Int(CGShieldingWindowLevel()) + 1)
        overlayWindow.backgroundColor = NSColor(white: 0, alpha: 0.6)
        overlayWindow.isOpaque = false
        overlayWindow.hasShadow = false
        overlayWindow.ignoresMouseEvents = true
        overlayWindow.collectionBehavior = [.canJoinAllSpaces, .stationary]

        overlayLabel = NSTextField(labelWithString: "")
        overlayLabel.frame = NSRect(x: 20, y: 5, width: sf.width - 40, height: overlayH - 10)
        overlayLabel.font = .systemFont(ofSize: 32, weight: .medium)
        overlayLabel.textColor = .white
        overlayLabel.backgroundColor = .clear
        overlayLabel.alignment = .center
        overlayWindow.contentView = overlayLabel
        overlayWindow.orderFront(nil)
    }

    func showList() {
        listView?.removeFromSuperview()
        let c = statusWindow.contentView!
        let w = c.frame.width, h = c.frame.height

        let emojis = ["🐠","🦈","🐙","🐬","🐳","🦑","🪸","🐡","🦭","🐚","🦐","🪼","🐟","🦀","🐋","🌊","🏝️","🐢","🦞","🫧","🧜‍♀️"]

        let cols = 3
        let rows = (wallpapers.count + cols - 1) / cols
        let cellW: CGFloat = 380
        let cellH: CGFloat = 100
        let gridW = cellW * CGFloat(cols)
        let gridH = cellH * CGFloat(rows)
        let originX = (w - gridW) / 2
        let originY = (h - gridH) / 2 - 30

        let container = NSView(frame: NSRect(x: originX, y: originY, width: gridW, height: gridH))
        for (i, wp) in wallpapers.enumerated() {
            let col = i % cols
            let row = i / cols
            let x = CGFloat(col) * cellW
            let y = gridH - CGFloat(row + 1) * cellH
            let emoji = emojis[i % emojis.count]

            // 屏保名称（大字）
            let nameLabel = NSTextField(labelWithString: "\(emoji) \(wp.zh)")
            nameLabel.frame = NSRect(x: x + 8, y: y + 50, width: cellW - 16, height: 40)
            nameLabel.font = .systemFont(ofSize: 28, weight: .medium)
            nameLabel.textColor = .white
            nameLabel.backgroundColor = .clear
            container.addSubview(nameLabel)

            // 别名提示（小字，黄色）
            let aliases = childAliases[wp.zh] ?? []
            let aliasText = aliases.isEmpty ? wp.en : "🗣️ \(aliases.joined(separator: "、"))"
            let aliasLabel = NSTextField(labelWithString: aliasText)
            aliasLabel.frame = NSRect(x: x + 38, y: y + 10, width: cellW - 46, height: 35)
            aliasLabel.font = .systemFont(ofSize: 20)
            aliasLabel.textColor = NSColor(red: 1.0, green: 0.9, blue: 0.4, alpha: 0.9)
            aliasLabel.backgroundColor = .clear
            container.addSubview(aliasLabel)
        }

        let wrapper = NSScrollView(frame: NSRect(x: originX, y: originY, width: gridW, height: gridH))
        wrapper.drawsBackground = false
        wrapper.documentView = container
        wrapper.hasVerticalScroller = false
        c.addSubview(wrapper)
        listView = wrapper
    }

    func setStatus(_ t: String) { DispatchQueue.main.async { self.statusLabel.stringValue = t } }
    func setRec(_ t: String) { DispatchQueue.main.async {
        self.recLabel.stringValue = "🗣️ \(t)"
        self.overlayLabel.stringValue = "🗣️ \(t)"
    } }
    @objc func quitApp() { NSApplication.shared.terminate(nil) }

    // MARK: - Speech

    func startListening() {
        task?.cancel(); task = nil
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))
        guard recognizer?.isAvailable == true else { setStatus("❌ 不可用"); return }

        request = SFSpeechAudioBufferRecognitionRequest()
        request!.shouldReportPartialResults = true
        if #available(macOS 13, *) { request!.requiresOnDeviceRecognition = false }
        // 提示词：告诉识别引擎我们期望听到的词汇
        request!.contextualStrings = ["润润要看", "润润", "要看", "退出", "换一个", "随便看看", "上一个",
            "鲸鱼", "鲨鱼", "海豚", "珊瑚", "水母", "海星", "海豹", "海藻", "海浪", "波浪", "魔鬼鱼", "鹦鹉鱼", "梭鱼", "杰克鱼"
        ] + wallpapers.flatMap { [$0.zh, $0.en] }

        let node = audioEngine.inputNode
        node.installTap(onBus: 0, bufferSize: 1024, format: node.outputFormat(forBus: 0)) { buf, _ in
            self.request?.append(buf)
        }
        audioEngine.prepare(); try! audioEngine.start()
        setStatus("🎤 润润～说「润润要看」开始吧！")
        showList()
        lastProcessedText = ""

        task = recognizer!.recognitionTask(with: request!) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                let text = result.bestTranscription.formattedString
                print("🗣️ [\(result.isFinal ? "终" : "…")] \(text)")
                self.setRec(text)

                self.silenceTimer?.invalidate()
                if result.isFinal {
                    self.process(text)
                } else {
                    self.silenceTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: false) { _ in
                        self.process(text)
                    }
                }
            }
            if error != nil { self.restart() }
        }
    }

    func restart() {
        guard !isRestarting else { return }
        isRestarting = true
        silenceTimer?.invalidate()
        audioEngine.stop(); audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio(); task?.cancel(); task = nil; request = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isRestarting = false
            self.startListening()
        }
    }

    func process(_ text: String) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, t != lastProcessedText else { restart(); return }
        lastProcessedText = t

        // 策略：任何包含"要看"或"润润"的文本都视为有效指令
        // 尝试提取"要看"后面的屏保名
        let hasWake = t.contains("要看") || t.contains("润润") || t.contains("润")
        var query: String? = nil

        // 语音退出视频播放
        if t.contains("退出") || t.contains("停") {
            if video.window != nil {
                print("🛑 语音退出播放")
                video.stop()
                currentlyPlaying = nil
                setStatus("🎤 润润～说「润润要看」开始吧！")
                showList()
            }
            restart(); return
        }

        // 换一个：切换到下一个屏保
        if t.contains("换一个") || t.contains("下一个") || t.contains("换个") {
            if let cur = currentlyPlaying, let idx = wallpapers.firstIndex(where: { $0.file == cur }) {
                let next = wallpapers[(idx + 1) % wallpapers.count]
                print("⏭️ 换一个: \(next.zh)")
                setStatus("🎬 正在播放: \(next.zh)")
                currentlyPlaying = next.file
                video.play(next.file) { [weak self] in self?.currentlyPlaying = nil; self?.restart() }
            }
            restart(); return
        }

        // 上一个：切换到上一个屏保
        if t.contains("上一个") {
            if let cur = currentlyPlaying, let idx = wallpapers.firstIndex(where: { $0.file == cur }) {
                let prev = wallpapers[(idx - 1 + wallpapers.count) % wallpapers.count]
                print("⏮️ 上一个: \(prev.zh)")
                setStatus("🎬 正在播放: \(prev.zh)")
                currentlyPlaying = prev.file
                video.play(prev.file) { [weak self] in self?.currentlyPlaying = nil; self?.restart() }
            }
            restart(); return
        }

        // 随便看看：随机播放一个（不重复当前的）
        if t.contains("随便") || t.contains("随机") {
            var candidates = wallpapers
            if let cur = currentlyPlaying { candidates = candidates.filter { $0.file != cur } }
            if let pick = candidates.randomElement() {
                print("🎲 随机: \(pick.zh)")
                setStatus("🎬 正在播放: \(pick.zh)")
                listView?.removeFromSuperview(); listView = nil
                currentlyPlaying = pick.file
                video.play(pick.file) { [weak self] in self?.currentlyPlaying = nil; self?.restart() }
            }
            restart(); return
        }

        // 提取"要看"后面的内容
        for kw in ["要看", "润润"] {
            if let r = t.range(of: kw, options: .backwards) {
                let after = String(t[r.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
                if !after.isEmpty { query = after; break }
            }
        }

        if let q = query, let wp = findWallpaper(q) {
            if currentlyPlaying == wp.file { restart(); return }
            print("🎯 命中: \(wp.zh) (\(wp.en))")
            setStatus("🎬 正在播放: \(wp.zh)")
            listView?.removeFromSuperview(); listView = nil
            currentlyPlaying = wp.file
            video.play(wp.file) { [weak self] in self?.currentlyPlaying = nil; self?.restart() }
            restart()
        } else if hasWake {
            setStatus("🐬 润润想看什么呀？说名字吧～")
            showList()
            restart()
        } else if let wp = findWallpaper(t) {
            if currentlyPlaying == wp.file { restart(); return }
            print("🎯 直接命中: \(wp.zh) (\(wp.en))")
            setStatus("🎬 正在播放: \(wp.zh)")
            listView?.removeFromSuperview(); listView = nil
            currentlyPlaying = wp.file
            video.play(wp.file) { [weak self] in self?.currentlyPlaying = nil; self?.restart() }
            restart()
        } else {
            restart()
        }
    }

    func findWallpaper(_ query: String) -> Wallpaper? {
        let q = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard q.count >= 2 else { return nil }

        // 1. Exact
        for wp in wallpapers {
            if wp.en.lowercased() == q || wp.zh == q { return wp }
        }
        // 2. Child-friendly alias (含拼音)
        let qp = toPinyin(q)
        for wp in wallpapers {
            if let aliases = childAliases[wp.zh] {
                for alias in aliases {
                    let ap = toPinyin(alias)
                    if q.contains(alias) || alias.contains(q) ||
                       qp == ap || qp.contains(ap) || ap.contains(qp) {
                        print("👶 别名: \(q) → \(alias) → \(wp.zh)")
                        return wp
                    }
                }
            }
        }
        // 3. Contains
        for wp in wallpapers {
            if wp.en.lowercased().contains(q) || wp.zh.contains(q) ||
               q.contains(wp.en.lowercased()) || q.contains(wp.zh) { return wp }
        }
        // 4. Pinyin exact/contains
        for wp in wallpapers {
            let zp = toPinyin(wp.zh)
            if qp == zp || qp.contains(zp) || zp.contains(qp) {
                print("🔤 拼音: \(q)(\(qp)) → \(wp.zh)(\(zp))")
                return wp
            }
        }
        // 5. Pinyin similarity
        var best: (Wallpaper, Double)? = nil
        for wp in wallpapers {
            let zp = toPinyin(wp.zh)
            let setA = Set(qp.split(separator: " ")), setB = Set(zp.split(separator: " "))
            let inter = setA.intersection(setB).count
            let union = setA.union(setB).count
            let s = union == 0 ? 0.0 : Double(inter) / Double(union)
            if s > (best?.1 ?? 0.7) { best = (wp, s) }
        }
        if let b = best {
            print("🔍 模糊: \(q) → \(b.0.zh) 相似度:\(b.1)")
            return b.0
        }
        return nil
    }
}

let app = NSApplication.shared
let d = AppDelegate()
app.delegate = d
app.setActivationPolicy(.regular)
app.activate(ignoringOtherApps: true)
app.run()
