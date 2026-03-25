import Foundation
import Darwin

struct CPUUsage: Sendable {
    let system: Double
    let user: Double
    let idle: Double

    var totalUsage: Double { system + user }
}

enum CPUStatsCollector {
    static func collect() throws -> CPUUsage {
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

        var totalSystem: Double = 0
        var totalUser: Double = 0
        var totalIdle: Double = 0

        for i in 0..<Int(numCPUs) {
            let offset = Int(CPU_STATE_MAX) * i
            let system = Double(cpuInfo[offset + Int(CPU_STATE_SYSTEM)])
            let user = Double(cpuInfo[offset + Int(CPU_STATE_USER)])
            let nice = Double(cpuInfo[offset + Int(CPU_STATE_NICE)])
            let idle = Double(cpuInfo[offset + Int(CPU_STATE_IDLE)])

            let total = system + user + nice + idle
            guard total > 0 else { continue }

            totalSystem += system / total
            totalUser += (user + nice) / total
            totalIdle += idle / total
        }

        let cpuCount = Double(numCPUs)
        guard cpuCount > 0 else {
            throw StatsError.collectionFailed("CPU: no processors found")
        }

        return CPUUsage(
            system: (totalSystem / cpuCount) * 100,
            user: (totalUser / cpuCount) * 100,
            idle: (totalIdle / cpuCount) * 100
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
