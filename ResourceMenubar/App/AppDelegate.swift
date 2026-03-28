import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var settingsWindow: NSWindow?
    private var menuBarHostingView: NSHostingView<MenuBarLabel>?
    let settings = AppSettings()
    lazy var statsVM = SystemStatsViewModel(settings: settings)

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            let label = MenuBarLabel(vm: statsVM, settings: settings)
            let hostingView = NSHostingView(rootView: label)
            hostingView.frame = button.bounds
            button.addSubview(hostingView)
            button.action = #selector(togglePopover)
            button.target = self
            menuBarHostingView = hostingView
            updateMenuBarSize()
        }

        observeStatsChanges()
        observeSettingsChanges()

        let popoverContent = DetailPopoverView(vm: statsVM, settings: settings, onOpenSettings: { [weak self] in
            self?.openSettings()
        })
        let hostingController = NSHostingController(rootView: popoverContent)
        popover = NSPopover()
        popover.contentViewController = hostingController
        popover.behavior = .transient

        statsVM.startPolling()
    }

    private func observeStatsChanges() {
        withObservationTracking {
            _ = statsVM.cpuUsage
            _ = statsVM.memoryUsage
            _ = statsVM.networkUsage
            _ = statsVM.diskUsage
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.updateMenuBarSize()
                self?.observeStatsChanges()
            }
        }
    }

    private func observeSettingsChanges() {
        withObservationTracking {
            _ = settings.resourceOrder
            _ = settings.resourceConfigs
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.updateMenuBarSize()
                await self?.statsVM.collectOnce()
                self?.observeSettingsChanges()
            }
        }
    }

    private func updateMenuBarSize() {
        guard let hostingView = menuBarHostingView,
              let button = statusItem.button else { return }
        let fittingSize = hostingView.fittingSize
        hostingView.frame = NSRect(origin: .zero, size: fittingSize)
        button.frame = NSRect(origin: button.frame.origin, size: fittingSize)
        statusItem.length = fittingSize.width
    }

    private func openSettings() {
        popover.performClose(nil)
        if settingsWindow == nil {
            let controller = NSHostingController(rootView: SettingsView(settings: settings))
            let window = NSWindow(contentViewController: controller)
            window.title = "Settings"
            window.styleMask = [.titled, .closable]
            window.setContentSize(NSSize(width: 500, height: 400))
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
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
