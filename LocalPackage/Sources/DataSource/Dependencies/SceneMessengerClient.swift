import SceneMessenger

public struct SceneMessengerClient: DependencyClient {
    public var open: @Sendable (SceneKey) -> Void
    public var close: @Sendable (SceneKey) -> Void

    public static let liveValue = Self(
        open: { SceneMessenger.open($0) },
        close: { SceneMessenger.close($0) }
    )

    public static let testValue = Self(
        open: { _ in },
        close: { _ in }
    )
}
