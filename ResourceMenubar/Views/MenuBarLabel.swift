import SwiftUI

struct MenuBarLabel: View {
    let vm: SystemStatsViewModel
    let settings: AppSettings

    var body: some View {
        HStack(spacing: 6) {
            ForEach(settings.resourceOrder) { type in
                if settings.isVisibleInMenuBar(type) {
                    resourceView(for: type)
                }
            }
        }
        .padding(.horizontal, 4)
    }

    @ViewBuilder
    private func resourceView(for type: ResourceType) -> some View {
        let config = settings.config(for: type)
        let color = CodableColor.color(from: config.accentColorHex)

        HStack(spacing: 2) {
            if config.menuBarIcon {
                Image(systemName: type.sfSymbol)
                    .font(.system(size: 10))
            }
            if config.menuBarText {
                Text(textValue(for: type))
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
            }
            if config.menuBarSparkline {
                SparklineChart(data: historyData(for: type), color: color)
            }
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

    private func compactBytes(_ bytes: UInt64) -> String {
        let d = Double(bytes)
        if d >= 1e9 { return String(format: "%.1fG", d / 1e9) }
        if d >= 1e6 { return String(format: "%.0fM", d / 1e6) }
        if d >= 1e3 { return String(format: "%.0fK", d / 1e3) }
        return "\(bytes)B"
    }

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
