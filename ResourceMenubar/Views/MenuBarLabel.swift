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
            return "MEM \(compactBytes(usage.used))"
        case .network:
            guard let usage = vm.networkUsage else { return "NET --" }
            return "↑\(compactRate(usage.rateOut)) ↓\(compactRate(usage.rateIn))"
        case .disk:
            guard let usage = vm.diskUsage else { return "DISK --" }
            return "R \(compactRate(usage.readRate)) W \(compactRate(usage.writeRate))"
        }
    }

    // Compact byte format: "1.4G", "500M", "100K", "500B"
    private func compactBytes(_ bytes: UInt64) -> String {
        let d = Double(bytes)
        if d >= 1e9 { return String(format: "%.1fG", d / 1e9) }
        if d >= 1e6 { return String(format: "%.0fM", d / 1e6) }
        if d >= 1e3 { return String(format: "%.0fK", d / 1e3) }
        return "\(bytes)B"
    }

    // Compact rate format: "1.4M", "500K", "100B" (no /s for brevity)
    private func compactRate(_ bps: Double) -> String {
        if bps >= 1e6 { return String(format: "%.0fM", bps / 1e6) }
        if bps >= 1e3 { return String(format: "%.0fK", bps / 1e3) }
        return "\(Int(bps))B"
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
