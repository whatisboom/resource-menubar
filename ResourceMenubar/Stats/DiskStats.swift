import Foundation
import IOKit

struct DiskUsage: Sendable {
    let readBytes: UInt64
    let writeBytes: UInt64
    let readRate: Double   // bytes/sec
    let writeRate: Double  // bytes/sec
}

final class DiskStatsCollector: Sendable {
    private struct Sample {
        let readBytes: UInt64
        let writeBytes: UInt64
        let timestamp: CFAbsoluteTime
    }

    private let lock = NSLock()
    nonisolated(unsafe) private var _previousSample: Sample?

    private var previousSample: Sample? {
        get { lock.withLock { _previousSample } }
        set { lock.withLock { _previousSample = newValue } }
    }

    func collect() throws -> DiskUsage {
        let matching = IOServiceMatching("IOBlockStorageDriver")
        var iterator: io_iterator_t = 0
        let result = IOServiceGetMatchingServices(kIOMainPortDefault, matching, &iterator)
        guard result == KERN_SUCCESS else {
            throw StatsError.collectionFailed("Disk: IOServiceGetMatchingServices failed")
        }
        defer { IOObjectRelease(iterator) }

        var totalRead: UInt64 = 0
        var totalWrite: UInt64 = 0

        var entry = IOIteratorNext(iterator)
        while entry != 0 {
            defer { IOObjectRelease(entry) }

            var properties: Unmanaged<CFMutableDictionary>?
            if IORegistryEntryCreateCFProperties(entry, &properties, kCFAllocatorDefault, 0) == KERN_SUCCESS,
               let dict = properties?.takeRetainedValue() as? [String: Any],
               let stats = dict["Statistics"] as? [String: Any] {
                if let read = stats["Bytes (Read)"] as? UInt64 {
                    totalRead += read
                }
                if let write = stats["Bytes (Write)"] as? UInt64 {
                    totalWrite += write
                }
            }

            entry = IOIteratorNext(iterator)
        }

        let now = CFAbsoluteTimeGetCurrent()
        var readRate: Double = 0
        var writeRate: Double = 0

        if let prev = previousSample {
            let elapsed = now - prev.timestamp
            if elapsed > 0 {
                if totalRead >= prev.readBytes {
                    readRate = Double(totalRead - prev.readBytes) / elapsed
                }
                if totalWrite >= prev.writeBytes {
                    writeRate = Double(totalWrite - prev.writeBytes) / elapsed
                }
            }
        }

        previousSample = Sample(readBytes: totalRead, writeBytes: totalWrite, timestamp: now)

        return DiskUsage(
            readBytes: totalRead, writeBytes: totalWrite,
            readRate: max(0, readRate), writeRate: max(0, writeRate)
        )
    }
}
