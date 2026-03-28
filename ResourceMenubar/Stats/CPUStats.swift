import Foundation
import Darwin

struct CPUUsage: Sendable {
    let system: Double
    let user: Double
    let idle: Double

    var totalUsage: Double { system + user }
}

final class CPUStatsCollector: Sendable {
    private struct Sample: Sendable {
        let perCPU: [(system: UInt64, user: UInt64, idle: UInt64)]
    }

    private let lock = NSLock()
    nonisolated(unsafe) private var _previousSample: Sample?

    private var previousSample: Sample? {
        get { lock.withLock { _previousSample } }
        set { lock.withLock { _previousSample = newValue } }
    }

    func collect() throws -> CPUUsage {
        var cpuInfo: processor_info_array_t?
        var numCPUInfo: mach_msg_type_number_t = 0
        var numCPUs: natural_t = 0

        let result = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &numCPUs,
            &cpuInfo,
            &numCPUInfo
        )

        guard result == KERN_SUCCESS, let cpuInfo else {
            throw StatsError.collectionFailed("CPU: kern result \(result)")
        }

        defer {
            vm_deallocate(
                mach_task_self_,
                vm_address_t(bitPattern: cpuInfo),
                vm_size_t(numCPUInfo) * vm_size_t(MemoryLayout<Int32>.stride)
            )
        }

        let cpuCount = Int(numCPUs)
        guard cpuCount > 0 else {
            throw StatsError.collectionFailed("CPU: no processors found")
        }

        var currentPerCPU: [(system: UInt64, user: UInt64, idle: UInt64)] = []
        for i in 0..<cpuCount {
            let offset = Int(CPU_STATE_MAX) * i
            let system = UInt64(cpuInfo[offset + Int(CPU_STATE_SYSTEM)])
            let user = UInt64(cpuInfo[offset + Int(CPU_STATE_USER)]) +
                       UInt64(cpuInfo[offset + Int(CPU_STATE_NICE)])
            let idle = UInt64(cpuInfo[offset + Int(CPU_STATE_IDLE)])
            currentPerCPU.append((system: system, user: user, idle: idle))
        }

        let currentSample = Sample(perCPU: currentPerCPU)
        defer { previousSample = currentSample }

        let prev = previousSample

        var totalSystem: Double = 0
        var totalUser: Double = 0
        var totalIdle: Double = 0

        for i in 0..<cpuCount {
            let cur = currentPerCPU[i]

            let dSystem: UInt64
            let dUser: UInt64
            let dIdle: UInt64

            if let prev, i < prev.perCPU.count {
                dSystem = cur.system - prev.perCPU[i].system
                dUser = cur.user - prev.perCPU[i].user
                dIdle = cur.idle - prev.perCPU[i].idle
            } else {
                dSystem = cur.system
                dUser = cur.user
                dIdle = cur.idle
            }

            let total = Double(dSystem + dUser + dIdle)
            guard total > 0 else { continue }

            totalSystem += Double(dSystem) / total
            totalUser += Double(dUser) / total
            totalIdle += Double(dIdle) / total
        }

        let count = Double(cpuCount)
        return CPUUsage(
            system: (totalSystem / count) * 100,
            user: (totalUser / count) * 100,
            idle: (totalIdle / count) * 100
        )
    }
}

enum StatsError: Error, LocalizedError {
    case collectionFailed(String)

    var errorDescription: String? {
        switch self {
        case .collectionFailed(let detail): "Stats collection failed: \(detail)"
        }
    }
}
