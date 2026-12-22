import Cocoa

guard CommandLine.arguments.count == 3 else {
    fputs("Usage: make_icon <input.png> <output.png>\n", stderr)
    exit(1)
}

let inputPath = CommandLine.arguments[1]
let outputPath = CommandLine.arguments[2]

guard let srcImage = NSImage(contentsOfFile: inputPath) else {
    fputs("Failed to load image: \(inputPath)\n", stderr)
    exit(1)
}

let size: CGFloat = 1024
let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: Int(size),
    pixelsHigh: Int(size),
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
)!

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

// macOS Big Sur+ squircle-like rounded rect (approx 22.37% corner radius) with margin
let iconRect = NSRect(x: 52, y: 52, width: size - 104, height: size - 104)
let path = NSBezierPath(roundedRect: iconRect, xRadius: 205, yRadius: 205)

// Cozy cream background matching --bg-cream (#f6efe2)
NSColor(calibratedRed: 0.965, green: 0.937, blue: 0.886, alpha: 1.0).setFill()
path.fill()

// Subtle warm brown border matching --brown-dark (#432f21) at low alpha
NSColor(calibratedRed: 0.263, green: 0.184, blue: 0.129, alpha: 0.18).setStroke()
path.lineWidth = 10
path.stroke()

// Draw puppy centered inside iconRect with comfortable padding
let padding: CGFloat = 110
let availW = iconRect.width - padding * 2
let availH = iconRect.height - padding * 2
let imgSize = srcImage.size
let scale = min(availW / imgSize.width, availH / imgSize.height)
let drawW = imgSize.width * scale
let drawH = imgSize.height * scale
let drawRect = NSRect(
    x: iconRect.midX - drawW / 2,
    y: iconRect.midY - drawH / 2,
    width: drawW,
    height: drawH
)

srcImage.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0)

NSGraphicsContext.restoreGraphicsState()

guard let pngData = rep.representation(using: .png, properties: [:]) else {
    fputs("Failed to encode PNG\n", stderr)
    exit(1)
}

try pngData.write(to: URL(fileURLWithPath: outputPath))
