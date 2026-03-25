import Foundation
import Darwin

struct NetworkUsage: Sendable {
    let bytesIn: UInt64
    let bytesOut: UInt64
    let rateIn: Double   // bytes/sec
    let rateOut: Double  // bytes/sec
}

final class NetworkStatsCollector: Sendable {
    private struct Sample {
        let bytesIn: UInt64
        let bytesOut: UInt64
        let timestamp: CFAbsoluteTime
    }

    private let lock = NSLock()
    nonisolated(unsafe) private var _previousSample: Sample?

    private var previousSample: Sample? {
        get { lock.withLock { _previousSample } }
        set { lock.withLock { _previousSample = newValue } }
    }

    func collect() throws -> NetworkUsage {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else {
            throw StatsError.collectionFailed("Network: getifaddrs failed")
        }
        defer { freeifaddrs(ifaddr) }

        var totalIn: UInt64 = 0
        var totalOut: UInt64 = 0

        var current = firstAddr
        while true {
            let flags = Int32(current.pointee.ifa_flags)
            if (flags & IFF_UP) != 0 && (flags & IFF_LOOPBACK) == 0 {
                if let addr = current.pointee.ifa_addr,
                   addr.pointee.sa_family == UInt8(AF_LINK),
                   let ifaData = current.pointee.ifa_data {
                    let data = unsafeBitCast(ifaData, to: UnsafeMutablePointer<if_data>.self)
                    totalIn += UInt64(data.pointee.ifi_ibytes)
                    totalOut += UInt64(data.pointee.ifi_obytes)
                }
            }
            guard let next = current.pointee.ifa_next else { break }
            current = next
        }

        let now = CFAbsoluteTimeGetCurrent()
        var rateIn: Double = 0
        var rateOut: Double = 0

        if let prev = previousSample {
            let elapsed = now - prev.timestamp
            if elapsed > 0 {
                if totalIn >= prev.bytesIn {
                    rateIn = Double(totalIn - prev.bytesIn) / elapsed
                }
                if totalOut >= prev.bytesOut {
                    rateOut = Double(totalOut - prev.bytesOut) / elapsed
                }
            }
        }

        previousSample = Sample(bytesIn: totalIn, bytesOut: totalOut, timestamp: now)

        return NetworkUsage(
            bytesIn: totalIn, bytesOut: totalOut,
            rateIn: max(0, rateIn), rateOut: max(0, rateOut)
        )
    }
}
