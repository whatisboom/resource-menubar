import Foundation

struct CPUUsage: Sendable {
    let system: Double
    let user: Double
    let idle: Double

    var totalUsage: Double { system + user }
}
