import AppKit

@MainActor
final class ClocktowerIconAnimator {
    private(set) var target: ClocktowerIcon?
    private var pose: ClocktowerIcon.Pose?
    private var animation: Task<Void, Never>?

    func show(_ icon: ClocktowerIcon, on button: NSButton) {
        guard target != icon else { return }
        target = icon
        animation?.cancel()
        animation = nil

        let end = icon.pose
        guard let start = pose, start != end, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else {
            pose = end
            button.image = icon.image()
            return
        }

        // Retarget from the displayed shape, even when a toggle coincides with
        // the start or end of quiet hours. No timer runs between changes.
        let began = ContinuousClock.now
        let duration = Duration.milliseconds(280)
        animation = Task { [weak self, weak button] in
            while !Task.isCancelled, let self, let button {
                let now = ContinuousClock.now
                let t = (now - began) / duration
                if t >= 1 || NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
                    self.pose = end
                    button.image = icon.image()
                    self.animation = nil
                    return
                }
                let frame = start.interpolated(to: end, progress: t * t * (3 - 2 * t))
                self.pose = frame
                button.image = frame.image()
                let nextFrame = min(now + .milliseconds(16), began + duration)
                try? await Task.sleep(until: nextFrame, tolerance: .milliseconds(1))
            }
        }
    }
}
