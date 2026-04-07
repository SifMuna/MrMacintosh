import AppKit
import SwiftUI

class MrMacintoshWindow: NSPanel {
    private var onDismiss: (() -> Void)?

    // Duration the character is visible before fading out
    private let visibleDuration: TimeInterval = 3.5

    init(near point: NSPoint) {
        let size = CGSize(width: 100, height: 155)

        // Position just below the click, offset right so he peeks from the side
        var x = point.x + 8
        var y = point.y - size.height - 4

        if let screen = NSScreen.main {
            let frame = screen.visibleFrame
            x = max(frame.minX, min(x, frame.maxX - size.width))
            y = max(frame.minY, min(y, frame.maxY - size.height))
        }

        super.init(
            contentRect: NSRect(x: x, y: y, width: size.width, height: size.height),
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        isFloatingPanel = true
        level = .popUpMenu
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let view = NSHostingView(rootView: CharacterView())
        view.frame = NSRect(origin: .zero, size: size)
        contentView = view
    }

    func show(onDismiss: @escaping () -> Void) {
        self.onDismiss = onDismiss
        alphaValue = 0
        orderFront(nil)

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.15
            animator().alphaValue = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + visibleDuration) { [weak self] in
            self?.dismiss()
        }
    }

    private func dismiss() {
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.45
            animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            self?.orderOut(nil)
            self?.onDismiss?()
        })
    }
}
