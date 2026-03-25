import Foundation

struct DiskUsage: Sendable {
    let readBytes: UInt64
    let writeBytes: UInt64
    let readRate: Double
    let writeRate: Double
}
