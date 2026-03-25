import SwiftUI

struct DetailPopoverView: View {
    let vm: SystemStatsViewModel
    let settings: AppSettings
    var onOpenSettings: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 12) {
                    if settings.isEnabled(.cpu), let usage = vm.cpuUsage {
                        ResourceRow(
                            title: "CPU",
                            value: String(format: "%.1f%%", usage.totalUsage),
                            percentage: usage.totalUsage,
                            sparklineData: vm.cpuHistory,
                            sparklineColor: .blue
                        )
                    }

                    if settings.isEnabled(.memory), let usage = vm.memoryUsage {
                        ResourceRow(
                            title: "Memory",
                            value: "\(ByteFormatter.format(bytes: usage.used)) / \(ByteFormatter.format(bytes: usage.total))",
                            percentage: usage.usedPercentage,
                            sparklineData: vm.memoryHistory,
                            sparklineColor: .orange
                        )
                    }

                    if settings.isEnabled(.network), let usage = vm.networkUsage {
                        ResourceRow(
                            title: "Network",
                            value: "↑\(ByteFormatter.formatRate(bytesPerSecond: usage.rateOut))  ↓\(ByteFormatter.formatRate(bytesPerSecond: usage.rateIn))",
                            percentage: nil,
                            sparklineData: vm.networkInHistory,
                            sparklineColor: .green
                        )
                    }

                    if settings.isEnabled(.disk), let usage = vm.diskUsage {
                        ResourceRow(
                            title: "Disk",
                            value: "R \(ByteFormatter.formatRate(bytesPerSecond: usage.readRate))  W \(ByteFormatter.formatRate(bytesPerSecond: usage.writeRate))",
                            percentage: nil,
                            sparklineData: vm.diskReadHistory,
                            sparklineColor: .purple
                        )
                    }
                }
                .padding()
            }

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
}
