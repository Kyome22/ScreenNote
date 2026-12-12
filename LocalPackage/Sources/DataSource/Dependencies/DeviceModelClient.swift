import DeviceModel

public struct DeviceModelClient: DependencyClient {
    public var current: @Sendable () -> DeviceModel?

    public static let liveValue = Self(
        current: { DeviceModel.current() }
    )

    public static let testValue = Self(
        current: { nil }
    )
}
