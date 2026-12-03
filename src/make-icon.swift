import AppKit
let img = NSImage(contentsOfFile: CommandLine.arguments[1])!
let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil)!
let rep = NSBitmapImageRep(cgImage: cg)
let w = cg.width, h = cg.height
for (x, y) in [(0, 0), (w - 1, 0), (5, h / 2), (w - 1, h - 1)] {
    let c = rep.colorAt(x: x, y: y)!; print("corner", x, y, "alpha", c.alphaComponent, "red", c.redComponent)
}
let dir = CommandLine.arguments[2]
try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let n = base * scale
        let c = CGContext(data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.interpolationQuality = .high
        let k = CGFloat(n) / CGFloat(max(w, h))
        c.draw(cg, in: CGRect(x: (CGFloat(n) - CGFloat(w) * k) / 2, y: (CGFloat(n) - CGFloat(h) * k) / 2,
                              width: CGFloat(w) * k, height: CGFloat(h) * k))
        let name = "icon_\(base)x\(base)\(scale == 2 ? "@2x" : "").png"
        try NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!
            .write(to: URL(fileURLWithPath: dir + "/" + name))
    }
}
print("size", w, h)
