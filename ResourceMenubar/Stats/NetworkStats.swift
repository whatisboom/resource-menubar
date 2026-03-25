import Foundation

struct NetworkUsage: Sendable {
    let bytesIn: UInt64
    let bytesOut: UInt64
    let rateIn: Double
    let rateOut: Double
}
