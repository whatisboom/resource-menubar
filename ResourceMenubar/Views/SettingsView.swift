import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @Bindable var settings: AppSettings
    @State private var selectedItem: SidebarItem = .resource(.cpu)

    enum SidebarItem: Hashable {
        case resource(ResourceType)
        case general
    }

    var body: some View {
        HSplitView {
            sidebar
                .frame(width: 120)

            detail
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 500, height: 400)
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            List(selection: $selectedItem) {
                Section("Resources") {
                    ForEach(settings.resourceOrder) { type in
                        Label(type.displayName, systemImage: type.sfSymbol)
                            .tag(SidebarItem.resource(type))
                    }
                    .onMove { from, to in
                        settings.resourceOrder.move(fromOffsets: from, toOffset: to)
                        settings.save()
                    }
                }

                Section {
                    Label("General", systemImage: "gear")
                        .tag(SidebarItem.general)
                }
            }
            .listStyle(.sidebar)
        }
    }

    @ViewBuilder
    private var detail: some View {
        switch selectedItem {
        case .resource(let type):
            resourceDetail(for: type)
        case .general:
            generalDetail
        }
    }

    private func resourceDetail(for type: ResourceType) -> some View {
        let config = Binding(
            get: { settings.config(for: type) },
            set: { settings.setConfig($0, for: type) }
        )

        return Form {
            Section("Menu Bar") {
                Toggle("Show in menu bar", isOn: config.showInMenuBar)

                Group {
                    Toggle("Icon", isOn: config.menuBarIcon)
                    Toggle("Text", isOn: config.menuBarText)
                    Toggle("Sparkline", isOn: config.menuBarSparkline)
                }
                .padding(.leading, 16)
                .disabled(!config.wrappedValue.showInMenuBar)
            }

            Section("Dropdown") {
                Toggle("Show in dropdown", isOn: config.showInDropdown)

                Group {
                    Toggle("Progress bar", isOn: config.dropdownProgressBar)
                    Toggle("Sparkline", isOn: config.dropdownSparkline)
                }
                .padding(.leading, 16)
                .disabled(!config.wrappedValue.showInDropdown)
            }

            Section("Appearance") {
                ColorPicker("Accent color", selection: Binding(
                    get: { CodableColor.color(from: config.wrappedValue.accentColorHex) },
                    set: { config.wrappedValue.accentColorHex = CodableColor.hex(from: $0) }
                ))
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private var generalDetail: some View {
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
        .formStyle(.grouped)
        .padding()
    }
}
