import DataSource
import Model
import SceneMessenger
import SwiftUI

public struct TriggerMethodPanelScene: Scene {
    @Environment(\.appDependencies) private var appDependencies
    @SceneState(.triggerMethodPanel) private var isPresented = false

    public init() {}

    public var body: some Scene {
        WindowScene(isPresented: $isPresented) {
            TriggerMethodPanel(appDependencies) { triggerMethod, modifierFlag in
                TriggerMethodView(triggerMethod: triggerMethod, modifierFlag: modifierFlag)
            }
        }
    }
}
