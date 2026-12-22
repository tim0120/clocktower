import AppKit

@main
struct GenerateIcon {
    @MainActor
    static func main() throws {
        let iconset = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
        for points in [16, 32, 128, 256, 512] {
            for scale in [1, 2] {
                let suffix = scale == 1 ? "" : "@2x"
                let name = "icon_\(points)x\(points)\(suffix).png"
                try render(pixels: points * scale).write(to: iconset.appendingPathComponent(name))
            }
        }
    }

    @MainActor
    private static func render(pixels: Int) throws -> Data {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
            bytesPerRow: 0, bitsPerPixel: 0
        ), let graphics = NSGraphicsContext(bitmapImageRep: bitmap) else {
            throw CocoaError(.fileWriteUnknown)
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = graphics
        defer { NSGraphicsContext.restoreGraphicsState() }
        let scale = CGFloat(pixels) / 1024
        graphics.cgContext.scaleBy(x: scale, y: scale)
        let tile = NSBezierPath(roundedRect: CGRect(x: 62, y: 62, width: 900, height: 900),
                                xRadius: 205, yRadius: 205)
        NSGradient(starting: NSColor(calibratedRed: 0.15, green: 0.20, blue: 0.28, alpha: 1),
                   ending: NSColor(calibratedRed: 0.06, green: 0.09, blue: 0.15, alpha: 1))?
            .draw(in: tile, angle: -90)
        let gold = NSColor(srgbRed: 1, green: 0.79, blue: 0.47, alpha: 1)
        ClocktowerIcon.on.image(size: 684, color: gold, template: false)
            .draw(in: CGRect(x: 170, y: 190, width: 684, height: 684))
        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        return png
    }
}
