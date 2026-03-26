import Foundation

@Observable
final class AppSettings {
    var resourceOrder: [ResourceType]
    var resourceConfigs: [ResourceType: ResourceConfig]
    var refreshInterval: TimeInterval

    private let defaults = UserDefaults.standard
    private static let orderKey = "resourceOrder"
    private static let configsKey = "resourceConfigs"
    private static let refreshIntervalKey = "refreshInterval"

    init() {
        if let savedOrder = defaults.stringArray(forKey: Self.orderKey) {
            let parsed = savedOrder.compactMap { ResourceType(rawValue: $0) }
            let missing = ResourceType.allCases.filter { !parsed.contains($0) }
            self.resourceOrder = parsed + missing
        } else {
            self.resourceOrder = Array(ResourceType.allCases)
        }

        if let data = defaults.data(forKey: Self.configsKey),
           let saved = try? JSONDecoder().decode([String: ResourceConfig].self, from: data) {
            var configs: [ResourceType: ResourceConfig] = [:]
            for (key, value) in saved {
                if let type = ResourceType(rawValue: key) {
                    configs[type] = value
                }
            }
            for type in ResourceType.allCases where configs[type] == nil {
                configs[type] = ResourceConfig()
            }
            self.resourceConfigs = configs
        } else {
            self.resourceConfigs = Dictionary(
                uniqueKeysWithValues: ResourceType.allCases.map { ($0, ResourceConfig()) }
            )
        }

        self.refreshInterval = defaults.object(forKey: Self.refreshIntervalKey) as? TimeInterval ?? 5.0
    }

    func config(for type: ResourceType) -> ResourceConfig {
        resourceConfigs[type] ?? ResourceConfig()
    }

    func setConfig(_ config: ResourceConfig, for type: ResourceType) {
        resourceConfigs[type] = config
        save()
    }

    func isVisibleInMenuBar(_ type: ResourceType) -> Bool {
        config(for: type).showInMenuBar
    }

    func isVisibleInDropdown(_ type: ResourceType) -> Bool {
        config(for: type).showInDropdown
    }

    func needsCollection(_ type: ResourceType) -> Bool {
        let c = config(for: type)
        return c.showInMenuBar || c.showInDropdown
    }

    func setRefreshInterval(_ interval: TimeInterval) {
        refreshInterval = interval
        save()
    }

    func save() {
        defaults.set(resourceOrder.map(\.rawValue), forKey: Self.orderKey)
        let configsDict = Dictionary(
            uniqueKeysWithValues: resourceConfigs.map { ($0.key.rawValue, $0.value) }
        )
        if let data = try? JSONEncoder().encode(configsDict) {
            defaults.set(data, forKey: Self.configsKey)
        }
        defaults.set(refreshInterval, forKey: Self.refreshIntervalKey)
        defaults.synchronize()
    }
}
