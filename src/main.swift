import AppKit
import Carbon.HIToolbox
import Vision

func recognize(_ image: CGImage) throws -> String {
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.recognitionLanguages = ["zh-Hant", "zh-Hans", "en-US"]
    req.usesLanguageCorrection = true
    try VNImageRequestHandler(cgImage: image).perform([req])
    // Group fragments into visual rows, top to bottom, then left to right.
    var rows: [[VNRecognizedTextObservation]] = []
    for o in (req.results ?? []).sorted(by: { $0.boundingBox.midY > $1.boundingBox.midY }) {
        if let first = rows.last?.first,
           abs(first.boundingBox.midY - o.boundingBox.midY) < first.boundingBox.height / 2 {
            rows[rows.count - 1].append(o)
        } else { rows.append([o]) }
    }
    return rows.map { row in
        row.sorted { $0.boundingBox.minX < $1.boundingBox.minX }
            .compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
    }.joined(separator: "\n")
}

func load(_ path: String) -> CGImage? {
    NSImage(contentsOfFile: path)?.cgImage(forProposedRect: nil, context: nil, hints: nil)
}

// Command-line mode for testing: QuickOCR image.png
if CommandLine.arguments.count > 1 {
    guard let img = load(CommandLine.arguments[1]) else { exit(1) }
    for _ in 1...3 {
        let t = Date()
        let s = try recognize(img)
        print(s); print(String(format: "-- %.2fs", Date().timeIntervalSince(t)))
    }
    exit(0)
}

var busy = false
var statusItem: NSStatusItem!

func flash(_ title: String) {
    statusItem.button?.title = title
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { statusItem.button?.title = "OCR" }
}

func capture() {
    if busy { return }
    busy = true
    let path = NSTemporaryDirectory() + "quickocr-\(UUID().uuidString).png"
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    p.arguments = ["-i", "-x", path]
    p.terminationHandler = { _ in
        DispatchQueue.global(qos: .userInteractive).async {
            let img = load(path)
            let text = img.flatMap { try? recognize($0) }
            try? FileManager.default.removeItem(atPath: path)
            DispatchQueue.main.async {
                busy = false
                if img == nil { return } // cancelled with Esc
                guard let t = text, !t.isEmpty else { NSSound.beep(); flash("OCR ✗"); return }
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(t, forType: .string)
                NSSound(named: "Pop")?.play()
                flash("OCR ✓")
            }
        }
    }
    do { try p.run() } catch { busy = false; NSSound.beep() }
}

// Remove captures left behind if a previous run quit or crashed during OCR.
let tmp = NSTemporaryDirectory()
for f in (try? FileManager.default.contentsOfDirectory(atPath: tmp)) ?? []
where f.hasPrefix("quickocr-") && f.hasSuffix(".png") {
    try? FileManager.default.removeItem(atPath: tmp + f)
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
statusItem.button?.title = "OCR"
let menu = NSMenu()
menu.addItem(withTitle: "Quit QuickOCR (⌥S captures)", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
statusItem.menu = menu

var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in capture(); return noErr }, 1, &spec, nil, nil)
var hotKey: EventHotKeyRef?
let status = RegisterEventHotKey(UInt32(kVK_ANSI_S), UInt32(optionKey),
    EventHotKeyID(signature: 0x514F4352, id: 1), GetApplicationEventTarget(), 0, &hotKey)
if status != noErr { statusItem.button?.title = "OCR: ⌥S taken" }

// Warm up the recognition model so the first real capture is fast.
DispatchQueue.global().async {
    if let c = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
       let i = c.makeImage() { _ = try? recognize(i) }
}
app.run()
