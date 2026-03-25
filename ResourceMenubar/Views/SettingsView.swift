import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        TabView {
            resourcesTab
                .tabItem { Label("Resources", systemImage: "gauge") }

            generalTab
                .tabItem { Label("General", systemImage: "gear") }
        }
        .frame(width: 350, height: 380)
    }

    private var resourcesTab: some View {
        Form {
            ForEach(ResourceType.allCases) { type in
                Section(type.displayName) {
                    Toggle("Show in menubar", isOn: Binding(
                        get: { settings.isEnabled(type) },
                        set: { settings.setEnabled($0, for: type) }
                    ))

                    Picker("Display mode", selection: Binding(
                        get: { settings.displayMode(for: type) },
                        set: { settings.setDisplayMode($0, for: type) }
                    )) {
                        ForEach(DisplayMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                }
            }
        }
        .padding()
    }

    private var generalTab: some View {
        Form {
            Section("Refresh Interval") {
                HStack {
                    Slider(
                        value: Binding(
                            get: { settings.refreshInterval },
                            set: { settings.setRefreshInterval($0) }
                        ),
                        in: 1...10,
                        step: 1
                    )
                    Text("\(Int(settings.refreshInterval))s")
                        .monospacedDigit()
                        .frame(width: 30)
                }
            }

            Section("Startup") {
                Toggle("Launch at login", isOn: Binding(
                    get: { SMAppService.mainApp.status == .enabled },
                    set: { enabled in
                        do {
                            if enabled {
                                try SMAppService.mainApp.register()
                            } else {
                                try SMAppService.mainApp.unregister()
                            }
                        } catch {
                            // Silently fail — user can toggle again
                        }
                    }
                ))
            }
        }
        .padding()
    }
}
