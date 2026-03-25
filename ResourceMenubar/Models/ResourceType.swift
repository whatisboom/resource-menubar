import Foundation

enum ResourceType: String, CaseIterable, Codable, Identifiable {
    case cpu, memory, network, disk

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .cpu: "CPU"
        case .memory: "Memory"
        case .network: "Network"
        case .disk: "Disk"
        }
    }

    var sfSymbol: String {
        switch self {
        case .cpu: "cpu"
        case .memory: "memorychip"
        case .network: "network"
        case .disk: "internaldrive"
        }
    }
}

enum DisplayMode: String, CaseIterable, Codable, Identifiable {
    case text, iconText, sparkline

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .text: "Text"
        case .iconText: "Icon + Text"
        case .sparkline: "Sparkline"
        }
    }
}
