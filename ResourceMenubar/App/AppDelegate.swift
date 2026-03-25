import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    let settings = AppSettings()
    lazy var statsVM = SystemStatsViewModel(settings: settings)

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.action = #selector(togglePopover)
            button.target = self
        }

        updateMenuBarView()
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

    // Re-register observation each time stats change so the menu bar label resizes
    private func observeStatsChanges() {
        withObservationTracking {
            _ = statsVM.cpuUsage
            _ = statsVM.memoryUsage
            _ = statsVM.networkUsage
            _ = statsVM.diskUsage
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.updateMenuBarView()
                self?.observeStatsChanges()
            }
        }
    }

    private func updateMenuBarView() {
        guard let button = statusItem.button else { return }
        button.subviews.forEach { $0.removeFromSuperview() }

        let hostingView = NSHostingView(rootView: MenuBarLabel(vm: statsVM, settings: settings))
        // Use a large candidate width so fittingSize can measure unconstrained
        hostingView.frame = NSRect(x: 0, y: 0, width: 600, height: 22)
        let fittingWidth = max(hostingView.fittingSize.width, 60)
        let height: CGFloat = 22
        hostingView.frame = NSRect(x: 0, y: 0, width: fittingWidth, height: height)
        statusItem.length = fittingWidth
        button.frame = NSRect(x: 0, y: 0, width: fittingWidth, height: height)
        button.addSubview(hostingView)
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
