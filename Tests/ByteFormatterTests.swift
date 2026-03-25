import Testing
@testable import ResourceMenubar

@Suite("Byte Formatter")
struct ByteFormatterTests {
    @Test func formatsBytes() {
        #expect(ByteFormatter.format(bytes: 500) == "500 B")
    }

    @Test func formatsKilobytes() {
        #expect(ByteFormatter.format(bytes: 1_536) == "1.5 KB")
    }

    @Test func formatsMegabytes() {
        #expect(ByteFormatter.format(bytes: 5_242_880) == "5.0 MB")
    }

    @Test func formatsGigabytes() {
        #expect(ByteFormatter.format(bytes: 8_589_934_592) == "8.0 GB")
    }

    @Test func formatsRate() {
        #expect(ByteFormatter.formatRate(bytesPerSecond: 1_500_000) == "1.4 MB/s")
    }

    @Test func formatsZero() {
        #expect(ByteFormatter.format(bytes: 0) == "0 B")
        #expect(ByteFormatter.formatRate(bytesPerSecond: 0) == "0 B/s")
    }
}
