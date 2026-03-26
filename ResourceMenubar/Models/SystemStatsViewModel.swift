import Foundation

@Observable
@MainActor
final class SystemStatsViewModel {
    let maxHistoryLength = 30

    var cpuUsage: CPUUsage?
    var memoryUsage: MemoryUsage?
    var networkUsage: NetworkUsage?
    var diskUsage: DiskUsage?

    var cpuHistory: [Double] = []
    var memoryHistory: [Double] = []
    var networkInHistory: [Double] = []
    var networkOutHistory: [Double] = []
    var diskReadHistory: [Double] = []
    var diskWriteHistory: [Double] = []

    private let settings: AppSettings
    private let cpuCollector = CPUStatsCollector()
    private let networkCollector = NetworkStatsCollector()
    private let diskCollector = DiskStatsCollector()
    private var pollingTask: Task<Void, Never>?

    init(settings: AppSettings) {
        self.settings = settings
    }

    func startPolling() {
        stopPolling()
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.collectOnce()
                let interval = await self?.settings.refreshInterval ?? 5.0
                do {
                    try await Task.sleep(for: .seconds(interval))
                } catch {
                    break
                }
            }
        }
    }

    func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }

    func collectOnce() async {
        if settings.needsCollection(.cpu) {
            if let usage = try? cpuCollector.collect() {
                cpuUsage = usage
                appendHistory(&cpuHistory, value: usage.totalUsage)
            }
        }

        if settings.needsCollection(.memory) {
            if let usage = try? MemoryStatsCollector.collect() {
                memoryUsage = usage
                appendHistory(&memoryHistory, value: usage.usedPercentage)
            }
        }

        if settings.needsCollection(.network) {
            if let usage = try? networkCollector.collect() {
                networkUsage = usage
                appendHistory(&networkInHistory, value: usage.rateIn)
                appendHistory(&networkOutHistory, value: usage.rateOut)
            }
        }

        if settings.needsCollection(.disk) {
            if let usage = try? diskCollector.collect() {
                diskUsage = usage
                appendHistory(&diskReadHistory, value: usage.readRate)
                appendHistory(&diskWriteHistory, value: usage.writeRate)
            }
        }
    }

    private func appendHistory(_ history: inout [Double], value: Double) {
        history.append(value)
        if history.count > maxHistoryLength {
            history.removeFirst()
        }
    }
}
