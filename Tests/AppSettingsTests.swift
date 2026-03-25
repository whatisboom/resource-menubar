import Foundation
import Testing
@testable import ResourceMenubar

private func clearDefaults() {
    UserDefaults.standard.removeObject(forKey: "enabledResources")
    UserDefaults.standard.removeObject(forKey: "displayModes")
    UserDefaults.standard.removeObject(forKey: "refreshInterval")
}

@Suite("App Settings")
struct AppSettingsTests {
    @Test func defaultsEnableAllResources() {
        clearDefaults()
        let settings = AppSettings()
        for type in ResourceType.allCases {
            #expect(settings.isEnabled(type))
        }
    }

    @Test func defaultDisplayModeIsText() {
        clearDefaults()
        let settings = AppSettings()
        for type in ResourceType.allCases {
            #expect(settings.displayMode(for: type) == .text)
        }
    }

    @Test func defaultRefreshIntervalIs5() {
        clearDefaults()
        let settings = AppSettings()
        #expect(settings.refreshInterval == 5.0)
    }

    @Test func canToggleResource() {
        clearDefaults()
        let settings = AppSettings()
        settings.setEnabled(false, for: .cpu)
        #expect(!settings.isEnabled(.cpu))
        #expect(settings.isEnabled(.memory)) // others unchanged
    }

    @Test func canChangeDisplayMode() {
        clearDefaults()
        let settings = AppSettings()
        settings.setDisplayMode(.sparkline, for: .network)
        #expect(settings.displayMode(for: .network) == .sparkline)
    }
}
