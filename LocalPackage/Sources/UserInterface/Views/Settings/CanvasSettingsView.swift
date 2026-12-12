import DataSource
import Model
import SwiftUI

struct CanvasSettingsView: View {
    @StateObject var store: CanvasSettings

    private let backgrounds: [Color] = [.white, .black]

    var body: some View {
        Form {
            Section {
                Toggle(isOn: Binding(
                    get: { store.clearAllObjects },
                    asyncSet: { await store.send(.clearAllObjectsToggleSwitched($0)) }
                )) {
                    Text("clearAllObjects", bundle: .module)
                }

                Picker(selection: Binding<ObjectType>(
                    get: { store.defaultObjectType },
                    asyncSet: { await store.send(.defaultObjectTypePickerSelected($0)) }
                )) {
                    ForEach(ObjectType.defaultObjects) { objectType in
                        Label {
                            Text(objectType.label)
                        } icon: {
                            Image(systemName: objectType.symbolName)
                        }
                        .labelStyle(.titleAndIcon)
                        .tag(objectType)
                    }
                } label: {
                    Text("defaultObjectType", bundle: .module)
                }
                .pickerStyle(.menu)

                LabeledContent {
                    Button {
                        Task {
                            await store.send(.defaultColorButtonTapped)
                        }
                    } label: {
                        EmptyView()
                    }
                    .buttonStyle(.color(Color.palette(at: store.defaultColorIndex)))
                    .popover(isPresented: $store.showingColorPopover, arrowEdge: .bottom) {
                        DefaultColorPopover(currentIndex: store.defaultColorIndex) { index in
                            await store.send(.defaultColorSelected(index))
                        }
                    }
                } label: {
                    Text("defaultColor", bundle: .module)
                }

                LabeledContent {
                    HStack(spacing: 8) {
                        Slider(value: $store.defaultOpacity, in: 0.2 ... 1.0) {
                            Text("defaultOpacity", bundle: .module)
                        } onEditingChanged: { editing in
                            Task {
                                await store.send(.defaultOpacityChanged(editing))
                            }
                        }
                        .labelsHidden()
                        Image(systemName: "checkerboard.rectangle")
                            .foregroundStyle(Color.primary.opacity(store.defaultOpacity))
                            .frame(width: 20, height: 20)
                    }
                } label: {
                    Text("defaultOpacity", bundle: .module)
                    Text(verbatim: String(format: "%.1f", store.defaultOpacity))
                        .monospacedDigit()
                }

                LabeledContent {
                    HStack(spacing: 8) {
                        Slider(value: $store.defaultLineWidth, in: 1 ... 20) {
                            Text("defaultLineWidth", bundle: .module)
                        } onEditingChanged: { editing in
                            Task {
                                await store.send(.defaultLineWidthChanged(editing))
                            }
                        }
                        .labelsHidden()
                        RoundedRectangle(cornerRadius: 2)
                            .foregroundStyle(Color.secondary)
                            .frame(width: 20, height: store.defaultLineWidth)
                            .frame(height: 20)
                    }
                } label: {
                    Text("defaultLineWidth", bundle: .module)
                    Text(verbatim: String(format: "%.1f", store.defaultLineWidth))
                        .monospacedDigit()
                }
            } header: {
                Text("object", bundle: .module)
            }

            Section {
                LabeledContent {
                    HStack(alignment: .center, spacing: 8) {
                        ForEach(backgrounds.indices, id: \.self) { index in
                            Button {
                                Task {
                                    await store.send(.backgroundColorSelected(index))
                                }
                            } label: {
                                EmptyView()
                            }
                            .buttonStyle(.selectableColor(
                                color: backgrounds[index],
                                selection: store.backgroundColorIndex == index
                            ))
                        }
                    }
                } label: {
                    Text("backgroundColor", bundle: .module)
                }

                LabeledContent {
                    HStack(spacing: 8) {
                        Slider(value: $store.backgroundOpacity, in: 0.02 ... 1.0) {
                            Text("backgroundOpacity", bundle: .module)
                        } onEditingChanged: { editing in
                            Task {
                                await store.send(.backgroundOpacityChanged(editing))
                            }
                        }
                        .labelsHidden()
                        Image(systemName: "checkerboard.rectangle")
                            .foregroundStyle(Color.primary.opacity(store.backgroundOpacity))
                            .frame(width: 20, height: 20)
                    }
                } label: {
                    Text("backgroundOpacity", bundle: .module)
                    Text(verbatim: String(format: "%.2f", store.backgroundOpacity))
                        .monospacedDigit()
                }
            } header: {
                Text("background", bundle: .module)
            }
        }
        .formStyle(.grouped)
        .task {
            await store.send(.viewAppeared(String(describing: Self.self)))
        }
    }
}

extension CanvasSettings: ObservableObject {}
