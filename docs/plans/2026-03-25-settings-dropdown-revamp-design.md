# Settings & Dropdown UX/UI Revamp

## Problem

The current settings couple menu bar and dropdown visibility into a single toggle. Display modes are mutually exclusive (text OR icon OR sparkline). Colors are hardcoded. Resource order is fixed. The dropdown doesn't adapt its size to hidden resources.

## Design

### Data Model

Replace the current flat settings with a per-resource config:

```swift
struct ResourceConfig: Codable {
    // Menu bar
    var showInMenuBar: Bool = true
    var menuBarIcon: Bool = false
    var menuBarText: Bool = true
    var menuBarSparkline: Bool = false

    // Dropdown
    var showInDropdown: Bool = true
    var dropdownProgressBar: Bool = true
    var dropdownSparkline: Bool = true

    // Shared
    var accentColorHex: String = "#007AFF"
}
```

Top-level settings:
- `resourceOrder: [ResourceType]` — controls ordering in both menu bar and dropdown
- `resourceConfigs: [ResourceType: ResourceConfig]` — per-resource config
- `refreshInterval: TimeInterval` — poll frequency

### Settings Window (macOS System Settings style)

~500x400 window with sidebar + detail panel.

**Left sidebar:**
- Draggable list of resource names (CPU, Memory, Network, Disk)
- Drag to reorder (affects both menu bar and dropdown order)
- "General" item at bottom, separated by divider

**Right detail panel (resource selected):**
- "Menu Bar" section: Show toggle + indented Icon/Text/Sparkline toggles
- "Dropdown" section: Show toggle + indented Progress bar/Sparkline toggles
- "Appearance" section: ColorPicker for accent color
- Sub-toggles disabled when parent "Show" is off

**Right detail panel (General selected):**
- Refresh interval slider (1-10s)
- Launch at login toggle

### Menu Bar Label

- Renders resources in `resourceOrder` sequence
- Only shows resources with `showInMenuBar = true`
- Icon, text, sparkline independently toggleable (any combination)
- Sparkline uses resource's accent color
- Fallback to "●" if nothing visible

### Dropdown Popover

- Renders resources in `resourceOrder` sequence
- Only shows resources with `showInDropdown = true`
- Progress bar and sparkline independently toggleable per resource
- Accent color applied to sparkline and progress bar
- Dynamically sizes height based on visible content (no fixed height)
- Width stays fixed at 280pt

### CodableColor

Store colors as hex strings in UserDefaults. Convert to/from SwiftUI Color for the UI. Use native macOS ColorPicker in settings.
