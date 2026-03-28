import Testing
@testable import ResourceMenubar

@Suite("CPU Stats")
struct CPUStatsTests {
    @Test func collectReturnsCPUUsage() throws {
        let collector = CPUStatsCollector()
        let usage = try collector.collect()
        #expect(usage.system >= 0 && usage.system <= 100)
        #expect(usage.user >= 0 && usage.user <= 100)
        #expect(usage.idle >= 0 && usage.idle <= 100)
        #expect(usage.totalUsage >= 0 && usage.totalUsage <= 100)
        let sum = usage.system + usage.user + usage.idle
        #expect(sum > 95 && sum < 105) // allow small rounding
    }
}
