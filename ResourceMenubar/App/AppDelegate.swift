import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var menuBarHostingView: NSHostingView<MenuBarLabel>?
    let settings = AppSettings()
    lazy var statsVM = SystemStatsViewModel(settings: settings)

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.action = #selector(togglePopover)
            button.target = self
        }

        setupMenuBarView()
        observeStatsChanges()

        let popoverContent = DetailPopoverView(vm: statsVM, settings: settings, onOpenSettings: { [weak self] in
            self?.openSettings()
        })
        let hostingController = NSHostingController(rootView: popoverContent)
        popover = NSPopover()
        popover.contentViewController = hostingController
        popover.behavior = .transient

        statsVM.startPolling()
    }

    // Create the hosting view once — SwiftUI re-renders it automatically via @Observable.
    // We only need to update the status item width when content changes.
    private func setupMenuBarView() {
        guard let button = statusItem.button else { return }
        let view = NSHostingView(rootView: MenuBarLabel(vm: statsVM, settings: settings))
        // Start with a generous width; resize after first layout pass
        view.frame = NSRect(x: 0, y: 0, width: 400, height: 22)
        statusItem.length = 400
        button.frame = view.frame
        button.addSubview(view)
        menuBarHostingView = view
        // Let SwiftUI do its first layout, then size correctly
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.resizeMenuBarView()
        }
    }

    // Observe stats changes to resize the status item after SwiftUI re-renders
    private func observeStatsChanges() {
        withObservationTracking {
            _ = statsVM.cpuUsage
            _ = statsVM.memoryUsage
            _ = statsVM.networkUsage
            _ = statsVM.diskUsage
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                // Brief delay so SwiftUI finishes rendering before we measure
                try? await Task.sleep(for: .milliseconds(50))
                self?.resizeMenuBarView()
                self?.observeStatsChanges()
            }
        }
    }

    private func resizeMenuBarView() {
        guard let view = menuBarHostingView, let button = statusItem.button else { return }
        let width = view.fittingSize.width
        guard width > 1 else { return } // ignore zero/degenerate measurements
        let height: CGFloat = 22
        view.frame = NSRect(x: 0, y: 0, width: width, height: height)
        statusItem.length = width
        button.frame = NSRect(x: 0, y: 0, width: width, height: height)
    }

    private func openSettings() {
        popover.performClose(nil)
        NSApp.activate(ignoringOtherApps: true)
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }
}
