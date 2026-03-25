import Foundation

@Observable
final class AppSettings {
    var enabledResources: Set<ResourceType>
    var displayModes: [ResourceType: DisplayMode]
    var refreshInterval: TimeInterval

    private let defaults = UserDefaults.standard
    private static let enabledKey = "enabledResources"
    private static let displayModesKey = "displayModes"
    private static let refreshIntervalKey = "refreshInterval"

    init() {
        if let savedEnabled = defaults.stringArray(forKey: Self.enabledKey) {
            self.enabledResources = Set(savedEnabled.compactMap { ResourceType(rawValue: $0) })
        } else {
            self.enabledResources = Set(ResourceType.allCases)
        }

        if let savedModes = defaults.dictionary(forKey: Self.displayModesKey) as? [String: String] {
            self.displayModes = Dictionary(
                uniqueKeysWithValues: savedModes.compactMap { key, value in
                    guard let type = ResourceType(rawValue: key),
                          let mode = DisplayMode(rawValue: value) else { return nil }
                    return (type, mode)
                }
            )
        } else {
            self.displayModes = Dictionary(
                uniqueKeysWithValues: ResourceType.allCases.map { ($0, DisplayMode.text) }
            )
        }

        self.refreshInterval = defaults.object(forKey: Self.refreshIntervalKey) as? TimeInterval ?? 5.0
    }

    func isEnabled(_ type: ResourceType) -> Bool {
        enabledResources.contains(type)
    }

    func setEnabled(_ enabled: Bool, for type: ResourceType) {
        if enabled {
            enabledResources.insert(type)
        } else {
            enabledResources.remove(type)
        }
        save()
    }

    func displayMode(for type: ResourceType) -> DisplayMode {
        displayModes[type] ?? .text
    }

    func setDisplayMode(_ mode: DisplayMode, for type: ResourceType) {
        displayModes[type] = mode
        save()
    }

    func setRefreshInterval(_ interval: TimeInterval) {
        refreshInterval = interval
        save()
    }

    private func save() {
        defaults.set(enabledResources.map(\.rawValue), forKey: Self.enabledKey)
        let modesDict = Dictionary(
            uniqueKeysWithValues: displayModes.map { ($0.key.rawValue, $0.value.rawValue) }
        )
        defaults.set(modesDict, forKey: Self.displayModesKey)
        defaults.set(refreshInterval, forKey: Self.refreshIntervalKey)
    }
}
