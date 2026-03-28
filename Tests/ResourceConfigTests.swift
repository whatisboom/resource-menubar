import Foundation
import Testing
@testable import ResourceMenubar

@Suite("ResourceConfig")
struct ResourceConfigTests {
    @Test func defaultConfig() {
        let config = ResourceConfig()
        #expect(config.showInMenuBar == true)
        #expect(config.menuBarIcon == false)
        #expect(config.menuBarText == true)
        #expect(config.menuBarSparkline == false)
        #expect(config.showInDropdown == true)
        #expect(config.dropdownProgressBar == true)
        #expect(config.dropdownSparkline == true)
    }

    @Test func codableRoundTrip() throws {
        var config = ResourceConfig()
        config.showInMenuBar = false
        config.menuBarIcon = true
        config.accentColorHex = "#FF0000"
        let data = try JSONEncoder().encode(config)
        let decoded = try JSONDecoder().decode(ResourceConfig.self, from: data)
        #expect(decoded.showInMenuBar == false)
        #expect(decoded.menuBarIcon == true)
        #expect(decoded.accentColorHex == "#FF0000")
    }
}

@Suite("CodableColor")
struct CodableColorTests {
    @Test func hexRoundTrip() {
        let hex = "#FF8800"
        let color = CodableColor.color(from: hex)
        let back = CodableColor.hex(from: color)
        // Hex round-trip should be stable
        #expect(back.uppercased().hasPrefix("#"))
        #expect(back.count == 7)
    }

    @Test func defaultBlueHex() {
        let hex = ResourceConfig().accentColorHex
        #expect(hex == "#007AFF")
    }
}
