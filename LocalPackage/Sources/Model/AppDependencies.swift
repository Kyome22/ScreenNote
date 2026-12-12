import DataSource
import SwiftUI

public struct AppDependencies: Sendable {
    public var appStateClient = AppStateClient.liveValue
    public var deviceModelClient = DeviceModelClient.liveValue
    public var loggingSystemClient = LoggingSystemClient.liveValue
    public var nsAppClient = NSAppClient.liveValue
    public var nsWorkspaceClient = NSWorkspaceClient.liveValue
    public var sceneMessengerClient = SceneMessengerClient.liveValue
    public var smAppServiceClient = SMAppServiceClient.liveValue
    public var spiceKeyClient = SpiceKeyClient.liveValue
    public var userDefaultsClient = UserDefaultsClient.liveValue

    static let shared = AppDependencies()
}

extension EnvironmentValues {
    @Entry public var appDependencies = AppDependencies.shared
}

extension AppDependencies {
    public static func testDependencies(
        appStateClient: AppStateClient = .testValue,
        deviceModelClient: DeviceModelClient = .testValue,
        loggingSystemClient: LoggingSystemClient = .testValue,
        nsAppClient: NSAppClient = .testValue,
        nsWorkspaceClient: NSWorkspaceClient = .testValue,
        sceneMessengerClient: SceneMessengerClient = .testValue,
        smAppServiceClient: SMAppServiceClient = .testValue,
        spiceKeyClient: SpiceKeyClient = .testValue,
        userDefaultsClient: UserDefaultsClient = .testValue
    ) -> AppDependencies {
        AppDependencies(
            appStateClient: appStateClient,
            deviceModelClient: deviceModelClient,
            loggingSystemClient: loggingSystemClient,
            nsAppClient: nsAppClient,
            nsWorkspaceClient: nsWorkspaceClient,
            sceneMessengerClient: sceneMessengerClient,
            smAppServiceClient: smAppServiceClient,
            spiceKeyClient: spiceKeyClient,
            userDefaultsClient: userDefaultsClient
        )
    }
}
