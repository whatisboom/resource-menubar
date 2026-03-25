import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var settingsWindow: NSWindow?
    let settings = AppSettings()
    lazy var statsVM = SystemStatsViewModel(settings: settings)

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.font = NSFont.monospacedSystemFont(ofSize: 11, weight: .medium)
            button.action = #selector(togglePopover)
            button.target = self
        }

        updateMenuBarTitle()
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

    private func observeStatsChanges() {
        withObservationTracking {
            _ = statsVM.cpuUsage
            _ = statsVM.memoryUsage
            _ = statsVM.networkUsage
            _ = statsVM.diskUsage
        } onChange: { [weak self] in
            Task { @MainActor [weak self] in
                self?.updateMenuBarTitle()
                self?.observeStatsChanges()
            }
        }
    }

    private func updateMenuBarTitle() {
        guard let button = statusItem.button else { return }
        var parts: [String] = []

        if settings.isEnabled(.cpu) {
            parts.append(statsVM.cpuUsage.map { String(format: "CPU %.0f%%", $0.totalUsage) } ?? "CPU --")
        }
        if settings.isEnabled(.memory) {
            parts.append(statsVM.memoryUsage.map { "MEM \(compactBytes($0.used))" } ?? "MEM --")
        }
        if settings.isEnabled(.network) {
            parts.append(statsVM.networkUsage.map { "↑\(compactRate($0.rateOut)) ↓\(compactRate($0.rateIn))" } ?? "NET --")
        }
        if settings.isEnabled(.disk) {
            parts.append(statsVM.diskUsage.map { "R \(compactRate($0.readRate)) W \(compactRate($0.writeRate))" } ?? "DISK --")
        }

        button.title = parts.isEmpty ? "●" : parts.joined(separator: "  ")
    }

    // "1.4G", "500M", "100K", "500B"
    private func compactBytes(_ bytes: UInt64) -> String {
        let d = Double(bytes)
        if d >= 1e9 { return String(format: "%.1fG", d / 1e9) }
        if d >= 1e6 { return String(format: "%.0fM", d / 1e6) }
        if d >= 1e3 { return String(format: "%.0fK", d / 1e3) }
        return "\(bytes)B"
    }

    // "1.4M", "500K", "100B"
    private func compactRate(_ bps: Double) -> String {
        if bps >= 1e6 { return String(format: "%.0fM", bps / 1e6) }
        if bps >= 1e3 { return String(format: "%.0fK", bps / 1e3) }
        return "\(Int(bps))B"
    }

    private func openSettings() {
        popover.performClose(nil)
        if settingsWindow == nil {
            let controller = NSHostingController(rootView: SettingsView(settings: settings))
            let window = NSWindow(contentViewController: controller)
            window.title = "Settings"
            window.styleMask = [.titled, .closable]
            window.setContentSize(controller.view.fittingSize)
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
