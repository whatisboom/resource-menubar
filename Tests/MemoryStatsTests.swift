import Testing
@testable import ResourceMenubar

@Suite("Memory Stats")
struct MemoryStatsTests {
    @Test func collectReturnsMemoryUsage() throws {
        let usage = try MemoryStatsCollector.collect()
        #expect(usage.total > 0)
        #expect(usage.used > 0)
        #expect(usage.used <= usage.total)
        #expect(usage.usedPercentage > 0 && usage.usedPercentage <= 100)
    }
}
