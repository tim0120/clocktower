import AppKit

/// The same 18-point tower appears in the menu bar and in the app icon.
/// Its dial, crescent and pause bars are drawn in the full body of the tower.
enum ClocktowerIcon: String, Sendable {
    case on, quiet, off

    /// Weights of the two non-dial faces. A new transition can start at any
    /// intermediate pose, even when the previous destination was different.
    struct Pose: Equatable, Sendable {
        let off: CGFloat
        let quiet: CGFloat

        func interpolated(to target: Self, progress: CGFloat) -> Self {
            guard progress > 0 else { return self }
            guard progress < 1 else { return target }
            return Pose(off: off + (target.off - off) * progress,
                        quiet: quiet + (target.quiet - quiet) * progress)
        }

        func image(size: CGFloat = 18, color: NSColor = .black, template: Bool = true) -> NSImage {
            ClocktowerIcon.render(self, size: size, color: color, template: template)
        }
    }

    var pose: Pose { Pose(off: self == .off ? 1 : 0, quiet: self == .quiet ? 1 : 0) }

    func image(size: CGFloat = 18, color: NSColor = .black, template: Bool = true) -> NSImage {
        pose.image(size: size, color: color, template: template)
    }

    func image(transitioningTo target: Self, progress: CGFloat, size: CGFloat = 18,
               color: NSColor = .black, template: Bool = true) -> NSImage {
        pose.interpolated(to: target.pose, progress: progress).image(size: size, color: color, template: template)
    }

    private static func render(_ pose: Pose, size: CGFloat, color: NSColor, template: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.saveGState()
            defer { context.restoreGState() }
            context.translateBy(x: rect.minX, y: rect.maxY)
            context.scaleBy(x: rect.width / 18, y: -rect.height / 18)
            context.setFillColor(color.cgColor)
            context.setStrokeColor(color.cgColor)
            context.setLineCap(.round)
            context.setLineJoin(.round)

            // The curved peak and the foot are part of one continuous outline.
            let tower = CGMutablePath()
            tower.move(to: CGPoint(x: 2, y: 15.5))
            tower.addLine(to: CGPoint(x: 2, y: 7))
            tower.addQuadCurve(to: CGPoint(x: 2.85, y: 5.25), control: CGPoint(x: 2, y: 5.85))
            tower.addLine(to: CGPoint(x: 8, y: 1))
            tower.addQuadCurve(to: CGPoint(x: 10, y: 1), control: CGPoint(x: 9, y: 0.25))
            tower.addLine(to: CGPoint(x: 15.15, y: 5.25))
            tower.addQuadCurve(to: CGPoint(x: 16, y: 7), control: CGPoint(x: 16, y: 5.85))
            tower.addLine(to: CGPoint(x: 16, y: 15.5))
            tower.addArc(center: CGPoint(x: 16.25, y: 16.25), radius: 0.75,
                         startAngle: -.pi / 2, endAngle: .pi / 2, clockwise: false)
            tower.addArc(center: CGPoint(x: 1.75, y: 16.25), radius: 0.75,
                         startAngle: .pi / 2, endAngle: 3 * .pi / 2, clockwise: false)
            tower.closeSubpath()

            // Preserve the exact still artwork and high-resolution app icon.
            switch pose {
            case on.pose: on.drawFace(tower, in: context)
            case off.pose: off.drawFace(tower, in: context)
            case quiet.pose: quiet.drawFace(tower, in: context)
            default: drawTransition(pose, tower: tower, in: context)
            }
            context.addPath(tower)
            context.fillPath(using: .evenOdd)
            return true
        }
        image.isTemplate = template
        return image
    }

    private func drawFace(_ tower: CGMutablePath, in context: CGContext) {
        switch self {
        case .on:
            tower.addEllipse(in: CGRect(x: 4, y: 5, width: 10, height: 10))
            context.setLineWidth(1.55)
            context.move(to: CGPoint(x: 9, y: 7))
            context.addLine(to: CGPoint(x: 9, y: 10))
            context.addLine(to: CGPoint(x: 11.5, y: 11.5))
        case .quiet:
            tower.move(to: CGPoint(x: 9.35, y: 5.6))
            tower.addCurve(to: CGPoint(x: 4.7, y: 10.86),
                           control1: CGPoint(x: 6.45, y: 5.45), control2: CGPoint(x: 4.25, y: 7.95))
            tower.addCurve(to: CGPoint(x: 13.25, y: 11.85),
                           control1: CGPoint(x: 5.25, y: 14.9), control2: CGPoint(x: 11.13, y: 16.2))
            tower.addQuadCurve(to: CGPoint(x: 12.89, y: 11.32), control: CGPoint(x: 13.57, y: 11.2))
            tower.addCurve(to: CGPoint(x: 9.52, y: 6.12),
                           control1: CGPoint(x: 9.6, y: 11.73), control2: CGPoint(x: 7.92, y: 8.56))
            tower.addQuadCurve(to: CGPoint(x: 9.35, y: 5.6), control: CGPoint(x: 9.88, y: 5.63))
            tower.closeSubpath()
        case .off:
            tower.move(to: CGPoint(x: 3.5, y: 15.5))
            tower.addLine(to: CGPoint(x: 3.5, y: 7))
            tower.addQuadCurve(to: CGPoint(x: 3.8, y: 6.43), control: CGPoint(x: 3.5, y: 6.65))
            tower.addLine(to: CGPoint(x: 9, y: 2.52))
            tower.addLine(to: CGPoint(x: 14.2, y: 6.43))
            tower.addQuadCurve(to: CGPoint(x: 14.5, y: 7), control: CGPoint(x: 14.5, y: 6.65))
            tower.addLine(to: CGPoint(x: 14.5, y: 15.5))
            tower.closeSubpath()

            context.setLineWidth(2)
            for x: CGFloat in [7, 11] {
                context.move(to: CGPoint(x: x, y: 8))
                context.addLine(to: CGPoint(x: x, y: 12.5))
            }
        }
        // Cutouts stay transparent so macOS can tint the template in either appearance.
        context.strokePath()
    }

    // Corresponding cutouts use one starting point and seven cubic Béziers.
    // Repeated points let the eaves collapse into a smooth dial and moon.
    private var contour: [CGFloat] {
        switch self {
        case .on: return [
            9,5,
            7.674,5, 6.402,5.527, 5.464,6.464,
            5.464,6.464, 5.464,6.464, 5.464,6.464,
            3.512,8.417, 3.512,11.583, 5.464,13.536,
            7.417,15.488, 10.583,15.488, 12.536,13.536,
            14.488,11.583, 14.488,8.417, 12.536,6.464,
            12.536,6.464, 12.536,6.464, 12.536,6.464,
            11.598,5.527, 10.326,5, 9,5
        ]
        case .quiet: return [
            9.35,5.6,
            7.9,5.525, 6.625,6.1125, 5.771,7.078,
            5.771,7.078, 5.771,7.078, 5.771,7.078,
            4.925,8.04, 4.475,9.405, 4.7,10.86,
            5.25,14.9, 11.13,16.2, 13.25,11.85,
            13.463,11.417, 13.343,11.24, 12.89,11.32,
            9.6,11.73, 7.92,8.56, 9.52,6.12,
            9.76,5.793, 9.703,5.62, 9.35,5.6
        ]
        case .off: return [
            9,2.52,
            7.3,3.8, 5.4,5.23, 3.8,6.43,
            3.6,6.58, 3.5,6.77, 3.5,7,
            3.5,9.8, 3.5,12.7, 3.5,15.5,
            7,15.5, 11,15.5, 14.5,15.5,
            14.5,12.7, 14.5,9.8, 14.5,7,
            14.5,6.77, 14.4,6.58, 14.2,6.43,
            12.6,5.23, 10.7,3.8, 9,2.52
        ]
        }
    }

    private static func drawTransition(_ pose: Pose, tower: CGMutablePath, in context: CGContext) {
        let dial = on.contour, outline = off.contour, moon = quiet.contour
        func coordinate(_ i: Int) -> CGFloat {
            dial[i] + pose.off * (outline[i] - dial[i]) + pose.quiet * (moon[i] - dial[i])
        }
        func point(_ i: Int) -> CGPoint {
            CGPoint(x: coordinate(i), y: coordinate(i + 1))
        }
        tower.move(to: point(0))
        for i in stride(from: 2, to: dial.count, by: 6) {
            tower.addCurve(to: point(i + 4), control1: point(i), control2: point(i + 2))
        }
        tower.closeSubpath()

        // The hands pivot apart into pause bars. As the moon fills the dial
        // they turn and retract, disappearing before the cutout closes.
        let fraction = min(1, pose.quiet / 0.56)
        let fade = 1 - fraction * fraction * (3 - 2 * fraction)
        guard fade > 0 else { return }
        let pause = pose.off / (1 - pose.quiet)
        let turn = pose.quiet * 1.55
        let minute = turn + (1 - pause) * 0.02 * sin(pause * .pi)
        let hour = 0.54042 + (.pi / 2 - 0.54042) * pause + turn
        let left = CGPoint(x: 9 - 2 * pause, y: 10 + 2.5 * pause)
        let right = CGPoint(x: 9 + 2 * pause, y: 10 - 2 * pause)
        let u = (3 + 1.5 * pause) * fade, v = (2.9155 + 1.5845 * pause) * fade
        context.setAlpha(fade)
        context.setLineWidth((1.55 + 0.45 * pause) * fade)
        context.move(to: left)
        context.addLine(to: CGPoint(x: left.x + u * sin(minute), y: left.y - u * cos(minute)))
        context.move(to: right)
        context.addLine(to: CGPoint(x: right.x + v * cos(hour), y: right.y + v * sin(hour)))
        context.strokePath()
        context.setAlpha(1)
    }
}
