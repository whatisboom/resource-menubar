import Foundation

struct MemoryUsage: Sendable {
    let used: UInt64
    let free: UInt64
    let total: UInt64

    var usedPercentage: Double {
        guard total > 0 else { return 0 }
        return Double(used) / Double(total) * 100.0
    }
}
