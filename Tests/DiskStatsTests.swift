import Testing
@testable import ResourceMenubar

@Suite("Disk Stats")
struct DiskStatsTests {
    @Test func collectReturnsDiskUsage() throws {
        let collector = DiskStatsCollector()
        let first = try collector.collect()
        #expect(first.readBytes >= 0)
        #expect(first.writeBytes >= 0)
        #expect(first.readRate == 0) // no previous sample
        #expect(first.writeRate == 0)
    }
}
