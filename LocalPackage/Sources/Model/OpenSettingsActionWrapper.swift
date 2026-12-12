public struct OpenSettingsActionWrapper: Sendable {
    private let action: @MainActor @Sendable () -> Void

    public init(action: @escaping @MainActor @Sendable () -> Void) {
        self.action = action
    }

    @MainActor func callAsFunction() {
        action()
    }
}
