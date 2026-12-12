import DataSource
import Foundation
import Observation

@MainActor @Observable
public final class MainMenu: Composable {
    private let appStateClient: AppStateClient
    private let nsAppClient: NSAppClient
    private let nsWorkspaceClient: NSWorkspaceClient
    private let logService: LogService

    @ObservationIgnored private var task: Task<Void, Never>?

    public var canvasVisibility: CanvasVisibility
    public let action: (Action) async -> Void

    public var environmentInfo: EnvironmentInfo {
        appStateClient.withLock(\.environmentInfo)
    }

    public init(
        _ appDependencies: AppDependencies,
        canvasVisibility: CanvasVisibility = .hidden,
        action: @escaping (Action) async -> Void = { _ in }
    ) {
        self.appStateClient = appDependencies.appStateClient
        self.nsAppClient = appDependencies.nsAppClient
        self.nsWorkspaceClient = appDependencies.nsWorkspaceClient
        self.logService = .init(appDependencies)
        self.canvasVisibility = canvasVisibility
        self.action = action
    }

    public func reduce(_ action: Action) async {
        switch action {
        case let .viewAppeared(screenName):
            logService.notice(.screenView(name: screenName))
            if let canvasVisibility = appStateClient.withLock(\.canvasVisibility.latestValue) {
                self.canvasVisibility = canvasVisibility
            }
            task?.cancel()
            task = Task { [weak self, appStateClient] in
                let stream = appStateClient.withLock(\.canvasVisibility.stream)
                for await value in stream {
                    self?.canvasVisibility = value
                }
            }

        case .viewDisappeared:
            task?.cancel()
            task = nil

        case .canvasVisibilityButtonTapped:
            appStateClient.send(\.canvasVisibility, canvasVisibility.toggled)

        case let .settingsButtonTapped(openSettings):
            nsAppClient.activate(true)
            openSettings()

        case .aboutButtonTapped:
            nsAppClient.activate(true)
            nsAppClient.orderFrontStandardAboutPanel(nil)

        case let .reportIssueButtonTapped(content):
            _ = nsWorkspaceClient.open(URL.mail(to: content))

        case .quitButtonTapped:
            nsAppClient.terminate(nil)
        }
    }

    public enum Action: Sendable {
        case viewAppeared(String)
        case viewDisappeared
        case canvasVisibilityButtonTapped
        case settingsButtonTapped(OpenSettingsActionWrapper)
        case aboutButtonTapped
        case reportIssueButtonTapped(IssueReportContent)
        case quitButtonTapped
    }
}
