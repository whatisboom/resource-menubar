import Foundation
import Testing
@testable import ResourceMenubar

private func clearDefaults() {
    let keys = ["resourceOrder", "resourceConfigs", "refreshInterval",
                "enabledResources", "displayModes"]
    for key in keys {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

@Suite("App Settings", .serialized)
struct AppSettingsTests {
    @Test func defaultOrderIsAllResources() {
        clearDefaults()
        let settings = AppSettings()
        #expect(settings.resourceOrder == [.cpu, .memory, .network, .disk])
    }

    @Test func defaultConfigShowsEverywhere() {
        clearDefaults()
        let settings = AppSettings()
        for type in ResourceType.allCases {
            let config = settings.config(for: type)
            #expect(config.showInMenuBar == true)
            #expect(config.showInDropdown == true)
        }
    }

    @Test func defaultRefreshIntervalIs5() {
        clearDefaults()
        let settings = AppSettings()
        #expect(settings.refreshInterval == 5.0)
    }

    @Test func canUpdateConfig() {
        clearDefaults()
        let settings = AppSettings()
        var config = settings.config(for: .cpu)
        config.showInMenuBar = false
        settings.setConfig(config, for: .cpu)
        #expect(settings.config(for: .cpu).showInMenuBar == false)
        // Others unchanged
        #expect(settings.config(for: .memory).showInMenuBar == true)
    }

    @Test func canReorder() {
        clearDefaults()
        let settings = AppSettings()
        settings.resourceOrder = [.disk, .network, .memory, .cpu]
        #expect(settings.resourceOrder.first == .disk)
    }

    @Test func configPersistsAcrossInstances() {
        clearDefaults()
        let settings1 = AppSettings()
        var config = settings1.config(for: .network)
        config.accentColorHex = "#FF0000"
        settings1.setConfig(config, for: .network)

        let settings2 = AppSettings()
        #expect(settings2.config(for: .network).accentColorHex == "#FF0000")
    }

    @Test func isVisibleInMenuBarConvenience() {
        clearDefaults()
        let settings = AppSettings()
        #expect(settings.isVisibleInMenuBar(.cpu) == true)
        var config = settings.config(for: .cpu)
        config.showInMenuBar = false
        settings.setConfig(config, for: .cpu)
        #expect(settings.isVisibleInMenuBar(.cpu) == false)
    }

    @Test func isVisibleInDropdownConvenience() {
        clearDefaults()
        let settings = AppSettings()
        #expect(settings.isVisibleInDropdown(.cpu) == true)
        var config = settings.config(for: .cpu)
        config.showInDropdown = false
        settings.setConfig(config, for: .cpu)
        #expect(settings.isVisibleInDropdown(.cpu) == false)
    }

    @Test func needsCollectionWhenVisibleAnywhere() {
        clearDefaults()
        let settings = AppSettings()
        #expect(settings.needsCollection(.cpu) == true)

        var config = settings.config(for: .cpu)
        config.showInMenuBar = false
        settings.setConfig(config, for: .cpu)
        // Still visible in dropdown
        #expect(settings.needsCollection(.cpu) == true)

        config.showInDropdown = false
        settings.setConfig(config, for: .cpu)
        // Hidden everywhere
        #expect(settings.needsCollection(.cpu) == false)
    }
}
