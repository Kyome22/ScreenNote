import DataSource
import Model
import SpiceKey
import SwiftUI

struct GeneralSettingsView: View {
    @StateObject var store: GeneralSettings

    var body: some View {
        Form {
            Section {
                Picker(selection: Binding<TriggerMethod>(
                    get: { store.triggerMethod },
                    asyncSet: { await store.send(.triggerMethodPickerSelected($0)) }
                )) {
                    ForEach(TriggerMethod.allCases) { method in
                        Text(method.label).tag(method)
                    }
                } label: {
                    Text("triggerMethod", bundle: .module)
                }
                .pickerStyle(.radioGroup)

                Picker(selection: Binding<ModifierFlag>(
                    get: { store.modifierFlag },
                    asyncSet: { await store.send(.modifierFlagPickerSelected($0)) }
                )) {
                    ForEach(ModifierFlag.allCases) { modifierFlag in
                        Text(modifierFlag.label).tag(modifierFlag)
                    }
                } label: {
                    Text("modifierKey", bundle: .module)
                }
                .pickerStyle(.menu)

                if store.triggerMethod == .longPressKey {
                    LabeledContent {
                        Slider(value: $store.longPressDuration, in: 0.5 ... 1.5) {
                            Text("longPressDuration", bundle: .module)
                        } onEditingChanged: { editing in
                            Task {
                                await store.send(.longPressDurationChanged(editing))
                            }
                        }
                        .labelsHidden()
                    } label: {
                        Text("longPressDuration", bundle: .module)
                        Text("\(store.longPressDuration)s", bundle: .module)
                            .monospacedDigit()
                    }
                }
            } header: {
                Text("shortcut", bundle: .module)
            }

            Section {
                Picker(selection: Binding<ToolBarPosition>(
                    get: { store.toolBarPosition },
                    asyncSet: { await store.send(.toolBarPositionPickerSelected($0)) }
                )) {
                    ForEach(ToolBarPosition.allCases) { position in
                        Text(position.label).tag(position)
                    }
                } label: {
                    Text("toolBarPosition", bundle: .module)
                }
                .pickerStyle(.menu)
            } header: {
                Text("toolBar", bundle: .module)
            }

            Section {
                Toggle(isOn: Binding(
                    get: { store.launchesAtLogin },
                    asyncSet: { await store.send(.launchAtLoginToggleSwitched($0)) }
                )) {
                    Text("launchAtLogin", bundle: .module)
                }

                Toggle(isOn: Binding(
                    get: { store.showsTriggerMethod },
                    asyncSet: { await store.send(.showTriggerMethodToggleSwitched($0)) }
                )) {
                    Text("showTriggerMethod", bundle: .module)
                }
            } header: {
                Text("launch", bundle: .module)
            }
        }
        .formStyle(.grouped)
        .animation(.default, value: store.triggerMethod)
        .frame(height: 470)
        .task {
            await store.send(.viewAppeared(String(describing: Self.self)))
        }
    }
}

extension GeneralSettings: ObservableObject {}
