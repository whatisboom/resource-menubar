import Testing
@testable import ResourceMenubar

@Suite("App Settings")
struct AppSettingsTests {
    @Test func defaultsEnableAllResources() {
        let settings = AppSettings()
        for type in ResourceType.allCases {
            #expect(settings.isEnabled(type))
        }
    }

    @Test func defaultDisplayModeIsText() {
        let settings = AppSettings()
        for type in ResourceType.allCases {
            #expect(settings.displayMode(for: type) == .text)
        }
    }

    @Test func defaultRefreshIntervalIs5() {
        let settings = AppSettings()
        #expect(settings.refreshInterval == 5.0)
    }

    @Test func canToggleResource() {
        let settings = AppSettings()
        settings.setEnabled(false, for: .cpu)
        #expect(!settings.isEnabled(.cpu))
        #expect(settings.isEnabled(.memory)) // others unchanged
    }

    @Test func canChangeDisplayMode() {
        let settings = AppSettings()
        settings.setDisplayMode(.sparkline, for: .network)
        #expect(settings.displayMode(for: .network) == .sparkline)
    }
}
