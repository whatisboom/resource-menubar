import Foundation

struct ResourceConfig: Codable, Equatable {
    var showInMenuBar: Bool = true
    var menuBarIcon: Bool = false
    var menuBarText: Bool = true
    var menuBarSparkline: Bool = false

    var showInDropdown: Bool = true
    var dropdownProgressBar: Bool = true
    var dropdownSparkline: Bool = true

    var accentColorHex: String = "#007AFF"
}
