import Testing
import Foundation
@testable import ResourceMenubar

@Suite("Network Stats")
struct NetworkStatsTests {
    @Test func collectReturnsNetworkUsage() throws {
        let collector = NetworkStatsCollector()
        let first = try collector.collect()
        #expect(first.bytesIn >= 0)
        #expect(first.bytesOut >= 0)
        #expect(first.rateIn == 0) // no previous sample
        #expect(first.rateOut == 0)

        Thread.sleep(forTimeInterval: 0.1)
        let second = try collector.collect()
        #expect(second.bytesIn >= first.bytesIn)
        #expect(second.rateIn >= 0)
        #expect(second.rateOut >= 0)
    }
}
