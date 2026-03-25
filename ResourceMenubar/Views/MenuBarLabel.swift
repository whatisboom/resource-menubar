import SwiftUI

struct MenuBarLabel: View {
    let vm: SystemStatsViewModel
    let settings: AppSettings

    var body: some View {
        HStack(spacing: 6) {
            if settings.isEnabled(.cpu) {
                resourceView(for: .cpu)
            }
            if settings.isEnabled(.memory) {
                resourceView(for: .memory)
            }
            if settings.isEnabled(.network) {
                resourceView(for: .network)
            }
            if settings.isEnabled(.disk) {
                resourceView(for: .disk)
            }
        }
        .padding(.horizontal, 4)
    }

    @ViewBuilder
    private func resourceView(for type: ResourceType) -> some View {
        switch settings.displayMode(for: type) {
        case .text:
            Text(textValue(for: type))
                .font(.system(size: 11, weight: .medium, design: .monospaced))
        case .iconText:
            HStack(spacing: 2) {
                Image(systemName: type.sfSymbol)
                    .font(.system(size: 10))
                Text(textValue(for: type))
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
            }
        case .sparkline:
            SparklineChart(data: historyData(for: type))
        }
    }

    private func textValue(for type: ResourceType) -> String {
        switch type {
        case .cpu:
            guard let usage = vm.cpuUsage else { return "CPU --" }
            return String(format: "CPU %.0f%%", usage.totalUsage)
        case .memory:
            guard let usage = vm.memoryUsage else { return "MEM --" }
            return "MEM \(ByteFormatter.format(bytes: usage.used))"
        case .network:
            guard let usage = vm.networkUsage else { return "NET --" }
            return "↑\(ByteFormatter.formatRate(bytesPerSecond: usage.rateOut)) ↓\(ByteFormatter.formatRate(bytesPerSecond: usage.rateIn))"
        case .disk:
            guard let usage = vm.diskUsage else { return "DISK --" }
            return "R \(ByteFormatter.formatRate(bytesPerSecond: usage.readRate)) W \(ByteFormatter.formatRate(bytesPerSecond: usage.writeRate))"
        }
    }

    private func historyData(for type: ResourceType) -> [Double] {
        switch type {
        case .cpu: vm.cpuHistory
        case .memory: vm.memoryHistory
        case .network: vm.networkInHistory
        case .disk: vm.diskReadHistory
        }
    }
}
