import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var activeWindow: MrMacintoshWindow?
    private var globalMonitor: Any?

    private var clickCount = 0
    private var clickThreshold: Int {
        let stored = UserDefaults.standard.integer(forKey: "clickThreshold")
        return stored > 0 ? stored : 200
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupStatusItem()
        startMonitoring()
    }

    private var iconHiddenKey: String { "hideMenuBarIcon" }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "person.fill", accessibilityDescription: nil)
            button.image?.size = NSSize(width: 16, height: 16)
        }

        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(withTitle: "Mr. Macintosh is watching...", action: nil, keyEquivalent: "")
            .isEnabled = false
        menu.addItem(.separator())

        let summonItem = NSMenuItem(title: "Summon Now", action: #selector(summonNow), keyEquivalent: "m")
        summonItem.target = self
        menu.addItem(summonItem)

        let settingsItem = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(.separator())

        let hideItem = NSMenuItem(title: "Hide Menu Bar Icon", action: #selector(toggleMenuBarIcon), keyEquivalent: "")
        hideItem.target = self
        menu.addItem(hideItem)

        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu

        if UserDefaults.standard.bool(forKey: iconHiddenKey) {
            statusItem.isVisible = false
        }
    }

    @objc private func toggleMenuBarIcon() {
        let nowHidden = statusItem.isVisible  // currently visible → about to hide
        statusItem.isVisible = !nowHidden
        UserDefaults.standard.set(nowHidden, forKey: iconHiddenKey)

        if nowHidden {
            let alert = NSAlert()
            alert.messageText = "Menu bar icon hidden"
            alert.informativeText = "Mr. Macintosh will still appear randomly.\n\nTo restore the icon, double-click the app while it's already running."
            alert.alertStyle = .informational
            alert.addButton(withTitle: "Got it")
            alert.runModal()
        }
    }

    private func startMonitoring() {
        // Monitor left-clicks globally; check if they land in the menu bar.
        // This works without Accessibility permission on macOS 13+
        // (observe-only monitor for mouse events).
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
            guard let self else { return }
            let loc = NSEvent.mouseLocation
            guard let screen = NSScreen.main else { return }
            // Menu bar occupies the top ~24 pt of the screen in AppKit coordinates
            if loc.y >= screen.frame.height - 28 {
                self.recordClick()
            }
        }

        // Also catch our own menu bar item clicks
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(ownMenuOpened),
            name: NSMenu.didBeginTrackingNotification,
            object: nil
        )
    }

    @objc private func ownMenuOpened(_ note: Notification) {
        // Don't count our own status menu — only foreign menus we happen to catch
        if let menu = note.object as? NSMenu, menu === statusItem.menu { return }
        recordClick()
    }

    private func recordClick() {
        clickCount += 1
        if clickCount >= clickThreshold {
            clickCount = 0
            summonNow()
        }
    }

    @objc private func openSettings() {
        SettingsWindow.show()
    }

    @objc func summonNow() {
        guard activeWindow == nil else { return }
        let loc = NSEvent.mouseLocation
        let window = MrMacintoshWindow(near: loc)
        activeWindow = window
        window.show { [weak self] in
            self?.activeWindow = nil
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        // User double-clicked the app while it was already running — restore the icon
        statusItem.isVisible = true
        UserDefaults.standard.set(false, forKey: iconHiddenKey)
        return true
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }
}

// MARK: - NSMenuDelegate

extension AppDelegate: NSMenuDelegate {
    func menuWillOpen(_ menu: NSMenu) {
        // Keep the toggle title accurate each time the menu opens
        if let item = menu.items.first(where: { $0.action == #selector(toggleMenuBarIcon) }) {
            item.title = statusItem.isVisible ? "Hide Menu Bar Icon" : "Show Menu Bar Icon"
        }
    }
}
