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
            if let u = statsVM.cpuUsage {
                parts.append(String(format: "CPU %.0f%%", u.totalUsage))
            } else {
                parts.append("CPU --")
            }
        }
        if settings.isEnabled(.memory) {
            if let u = statsVM.memoryUsage {
                parts.append("MEM \(ByteFormatter.format(bytes: u.used))")
            } else {
                parts.append("MEM --")
            }
        }
        if settings.isEnabled(.network) {
            if let u = statsVM.networkUsage {
                parts.append("↑\(ByteFormatter.formatRate(bytesPerSecond: u.rateOut)) ↓\(ByteFormatter.formatRate(bytesPerSecond: u.rateIn))")
            } else {
                parts.append("NET --")
            }
        }
        if settings.isEnabled(.disk) {
            if let u = statsVM.diskUsage {
                parts.append("R \(ByteFormatter.formatRate(bytesPerSecond: u.readRate)) W \(ByteFormatter.formatRate(bytesPerSecond: u.writeRate))")
            } else {
                parts.append("DISK --")
            }
        }

        button.title = parts.isEmpty ? "●" : parts.joined(separator: "  ")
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
