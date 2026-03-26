import SwiftUI

struct DetailPopoverView: View {
    let vm: SystemStatsViewModel
    let settings: AppSettings
    var onOpenSettings: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 12) {
                ForEach(settings.resourceOrder) { type in
                    if settings.isVisibleInDropdown(type) {
                        resourceRow(for: type)
                    }
                }
            }
            .padding()

            Divider()

            HStack {
                Button {
                    onOpenSettings?()
                } label: {
                    Label("Settings", systemImage: "gear")
                }
                .buttonStyle(.borderless)

                Spacer()

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .frame(width: 280)
    }

    @ViewBuilder
    private func resourceRow(for type: ResourceType) -> some View {
        let config = settings.config(for: type)
        let color = CodableColor.color(from: config.accentColorHex)

        switch type {
        case .cpu:
            if let usage = vm.cpuUsage {
                ResourceRow(
                    title: "CPU",
                    value: String(format: "%.1f%%", usage.totalUsage),
                    percentage: usage.totalUsage,
                    sparklineData: vm.cpuHistory,
                    sparklineColor: color,
                    showProgressBar: config.dropdownProgressBar,
                    showSparkline: config.dropdownSparkline
                )
            }
        case .memory:
            if let usage = vm.memoryUsage {
                ResourceRow(
                    title: "Memory",
                    value: "\(ByteFormatter.format(bytes: usage.used)) / \(ByteFormatter.format(bytes: usage.total))",
                    percentage: usage.usedPercentage,
                    sparklineData: vm.memoryHistory,
                    sparklineColor: color,
                    showProgressBar: config.dropdownProgressBar,
                    showSparkline: config.dropdownSparkline
                )
            }
        case .network:
            if let usage = vm.networkUsage {
                ResourceRow(
                    title: "Network",
                    value: "↑\(ByteFormatter.formatRate(bytesPerSecond: usage.rateOut))  ↓\(ByteFormatter.formatRate(bytesPerSecond: usage.rateIn))",
                    percentage: nil,
                    sparklineData: vm.networkInHistory,
                    sparklineColor: color,
                    showProgressBar: config.dropdownProgressBar,
                    showSparkline: config.dropdownSparkline
                )
            }
        case .disk:
            if let usage = vm.diskUsage {
                ResourceRow(
                    title: "Disk",
                    value: "R \(ByteFormatter.formatRate(bytesPerSecond: usage.readRate))  W \(ByteFormatter.formatRate(bytesPerSecond: usage.writeRate))",
                    percentage: nil,
                    sparklineData: vm.diskReadHistory,
                    sparklineColor: color,
                    showProgressBar: config.dropdownProgressBar,
                    showSparkline: config.dropdownSparkline
                )
            }
        }
    }
}
