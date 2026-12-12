import DataSource

struct PanelService {
    private let nsAppClient: NSAppClient
    private let sceneMessengerClient: SceneMessengerClient
    private let userDefaultsRepository: UserDefaultsRepository

    init(_ appDependencies: AppDependencies) {
        nsAppClient = appDependencies.nsAppClient
        sceneMessengerClient = appDependencies.sceneMessengerClient
        userDefaultsRepository = .init(appDependencies.userDefaultsClient)
    }

    func showTriggerMethodPanel() {
        if userDefaultsRepository.showsTriggerMethod {
            sceneMessengerClient.open(.triggerMethodPanel)
        }
    }

    func hideTriggerMethodPanel() {
        sceneMessengerClient.close(.triggerMethodPanel)
    }

    @MainActor
    func toggleWorkspacePanel(to visivility: CanvasVisibility) {
        switch visivility {
        case .visible:
            sceneMessengerClient.open(.workspacePanel)
            nsAppClient.activate(true)
        case .hidden:
            sceneMessengerClient.close(.workspacePanel)
        }
    }
}
