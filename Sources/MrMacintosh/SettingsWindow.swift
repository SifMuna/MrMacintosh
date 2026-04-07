import AppKit
import SwiftUI

class SettingsWindow: NSWindow {
    private static var shared: SettingsWindow?

    static func show() {
        if let existing = shared {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        let win = SettingsWindow()
        shared = win
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private init() {
        let content = NSHostingView(rootView: SettingsView())
        let size = content.fittingSize

        super.init(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )

        title = "Mr. Macintosh"
        contentView = content
        isReleasedWhenClosed = false
        center()

        NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification,
            object: self,
            queue: .main
        ) { _ in SettingsWindow.shared = nil }
    }
}
