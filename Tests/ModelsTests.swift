import Testing
@testable import ResourceMenubar

@Suite("Resource Types")
struct ResourceTypeTests {
    @Test func allResourceTypesExist() {
        let allTypes: [ResourceType] = [.cpu, .memory, .network, .disk]
        #expect(allTypes.count == 4)
    }

    @Test func allDisplayModesExist() {
        let allModes: [DisplayMode] = [.text, .iconText, .sparkline]
        #expect(allModes.count == 3)
    }

    @Test func resourceTypeHasDisplayName() {
        #expect(ResourceType.cpu.displayName == "CPU")
        #expect(ResourceType.memory.displayName == "Memory")
        #expect(ResourceType.network.displayName == "Network")
        #expect(ResourceType.disk.displayName == "Disk")
    }

    @Test func resourceTypeHasSFSymbol() {
        for type in ResourceType.allCases {
            #expect(!type.sfSymbol.isEmpty)
        }
    }
}

@Suite("Stat Structs")
struct StatStructTests {
    @Test func cpuUsageComputesTotalPercentage() {
        let usage = CPUUsage(system: 10.0, user: 35.0, idle: 55.0)
        #expect(usage.totalUsage == 45.0)
    }

    @Test func memoryUsageComputesUsedPercentage() {
        let usage = MemoryUsage(
            used: 8 * 1024 * 1024 * 1024,
            free: 8 * 1024 * 1024 * 1024,
            total: 16 * 1024 * 1024 * 1024
        )
        #expect(usage.usedPercentage == 50.0)
    }

    @Test func networkUsageStoresRates() {
        let usage = NetworkUsage(
            bytesIn: 1000, bytesOut: 500,
            rateIn: 1_500_000, rateOut: 250_000
        )
        #expect(usage.rateIn == 1_500_000)
        #expect(usage.rateOut == 250_000)
    }

    @Test func diskUsageStoresRates() {
        let usage = DiskUsage(
            readBytes: 1000, writeBytes: 2000,
            readRate: 50_000_000, writeRate: 10_000_000
        )
        #expect(usage.readRate == 50_000_000)
        #expect(usage.writeRate == 10_000_000)
    }
}
