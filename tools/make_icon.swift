#!/usr/bin/env swift
import AppKit

// Иконка Полигона: небо, солнце, зелёные холмы и оранжевый трамплин.
func renderIcon(size: CGFloat) -> Data? {
    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil,
                                     pixelsWide: Int(size), pixelsHigh: Int(size),
                                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                     isPlanar: false, colorSpaceName: .deviceRGB,
                                     bytesPerRow: 0, bitsPerPixel: 0) else { return nil }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    defer { NSGraphicsContext.restoreGraphicsState() }
    guard let ctx = NSGraphicsContext.current?.cgContext else { return nil }

    let inset = size * 0.055
    let rect = CGRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
    NSBezierPath(roundedRect: rect, xRadius: size * 0.225, yRadius: size * 0.225).addClip()

    // Небо.
    let sky = [NSColor(calibratedRed: 0.36, green: 0.62, blue: 0.93, alpha: 1).cgColor,
               NSColor(calibratedRed: 0.80, green: 0.90, blue: 0.98, alpha: 1).cgColor]
    if let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: sky as CFArray, locations: [0, 1]) {
        ctx.drawLinearGradient(g, start: CGPoint(x: 0, y: size), end: CGPoint(x: 0, y: size * 0.3), options: [])
    }

    // Солнце.
    NSColor(calibratedRed: 1.0, green: 0.86, blue: 0.35, alpha: 1).setFill()
    let sr = size * 0.09
    ctx.fillEllipse(in: CGRect(x: size * 0.68 - sr, y: size * 0.74 - sr, width: sr * 2, height: sr * 2))

    func hill(_ color: NSColor, _ points: [(CGFloat, CGFloat)]) {
        color.setFill()
        let p = NSBezierPath()
        p.move(to: CGPoint(x: 0, y: 0))
        p.line(to: CGPoint(x: 0, y: points[0].1 * size))
        for i in 1..<points.count {
            let a = points[i - 1], b = points[i]
            let mx = (a.0 + b.0) / 2 * size
            p.curve(to: CGPoint(x: b.0 * size, y: b.1 * size),
                    controlPoint1: CGPoint(x: mx, y: a.1 * size), controlPoint2: CGPoint(x: mx, y: b.1 * size))
        }
        p.line(to: CGPoint(x: size, y: 0))
        p.close()
        p.fill()
    }
    hill(NSColor(calibratedRed: 0.36, green: 0.66, blue: 0.36, alpha: 1), [(0, 0.48), (0.35, 0.60), (0.75, 0.44), (1, 0.52)])
    hill(NSColor(calibratedRed: 0.22, green: 0.50, blue: 0.24, alpha: 1), [(0, 0.34), (0.45, 0.28), (0.8, 0.38), (1, 0.33)])

    // Трамплин.
    NSColor(calibratedRed: 0.96, green: 0.52, blue: 0.16, alpha: 1).setFill()
    let ramp = NSBezierPath()
    ramp.move(to: CGPoint(x: size * 0.22, y: size * 0.30))
    ramp.curve(to: CGPoint(x: size * 0.60, y: size * 0.46),
               controlPoint1: CGPoint(x: size * 0.42, y: size * 0.30), controlPoint2: CGPoint(x: size * 0.52, y: size * 0.36))
    ramp.line(to: CGPoint(x: size * 0.60, y: size * 0.28))
    ramp.close()
    ramp.fill()

    return rep.representation(using: .png, properties: [:])
}

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
for s in [16, 32, 64, 128, 256, 512, 1024] {
    if let data = renderIcon(size: CGFloat(s)) {
        try? data.write(to: URL(fileURLWithPath: "\(out)/icon_\(s)x\(s).png"))
    }
}
print("ok")
