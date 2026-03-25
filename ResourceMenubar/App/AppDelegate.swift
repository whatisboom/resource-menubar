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

        let popoverContent = DetailPopoverView(vm: statsVM, settings: settings)
        let hostingController = NSHostingController(rootView: popoverContent)
        popover = NSPopover()
        popover.contentViewController = hostingController
        popover.behavior = .transient

        statsVM.startPolling()
    }

    private func updateMenuBarView() {
        guard let button = statusItem.button else { return }

        // Remove any existing hosted subview
        button.subviews.forEach { $0.removeFromSuperview() }

        let menuBarView = MenuBarLabel(vm: statsVM, settings: settings)
        let hostingView = NSHostingView(rootView: menuBarView)

        // Size the hosting view to its natural content size within menubar height
        let fittingSize = hostingView.fittingSize
        let height: CGFloat = 22
        let width = max(fittingSize.width, 60)
        hostingView.frame = NSRect(x: 0, y: 0, width: width, height: height)
        statusItem.length = width
        button.frame = NSRect(x: 0, y: 0, width: width, height: height)
        button.addSubview(hostingView)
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
