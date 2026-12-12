import DataSource
import Model
import SwiftUI

struct MainMenuView: View {
    @Environment(\.openSettings) private var openSettings
    @StateObject var store: MainMenu

    var body: some View {
        VStack {
            Button {
                Task {
                    await store.send(.canvasVisibilityButtonTapped)
                }
            } label: {
                Text(store.canvasVisibility.label)
            }
            Divider()
            Button {
                Task {
                    await store.send(.settingsButtonTapped(.init { openSettings() }))
                }
            } label: {
                Text("settings", bundle: .module)
            }
            Divider()
            Button {
                Task {
                    await store.send(.aboutButtonTapped)
                }
            } label: {
                Text("aboutApp", bundle: .module)
            }
            Button {
                Task {
                    await store.send(.reportIssueButtonTapped(.init(
                        subject: String(localized: "mailSubject\(store.environmentInfo.appName)", bundle: .module),
                        body: String(format: String(localized: "mailBody", bundle: .module), arguments: store.environmentInfo.items)
                    )))
                }
            } label: {
                Text("reportAnIssue", bundle: .module)
            }
            Button {
                Task {
                    await store.send(.quitButtonTapped)
                }
            } label: {
                Text("quitApp", bundle: .module)
            }
        }
        .task {
            await store.send(.viewAppeared(String(describing: Self.self)))
        }
        .onDisappear {
            Task {
                await store.send(.viewDisappeared)
            }
        }
    }
}

extension MainMenu: ObservableObject {}
