import DataSource
import Model
import SceneMessenger
import SwiftUI

public struct WorkspacePanelScene: Scene {
    @Environment(\.appDependencies) private var appDependencies
    @SceneState(.workspacePanel) private var isPresented = false

    public init() {}

    public var body: some Scene {
        WindowScene(isPresented: $isPresented) {
            WorkspacePanel(appDependencies) {
                WorkspaceView(store: .init(appDependencies))
            }
        }
    }
}
