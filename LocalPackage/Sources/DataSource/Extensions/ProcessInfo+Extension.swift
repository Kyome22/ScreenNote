import Foundation

extension ProcessInfo {
    static var needsResetUserDefaults: Bool {
#if DEBUG
        Self.processInfo.environment["RESET_USER_DEFAULTS"] == "YES"
#else
        false
#endif
    }

    static var needsShowAllData: Bool {
#if DEBUG
        Self.processInfo.environment["SHOW_ALL_DATA"] == "YES"
#else
        false
#endif
    }

    public static var systemVersion: String {
        let osv = ProcessInfo.processInfo.operatingSystemVersion
        return "\(osv.majorVersion).\(osv.minorVersion).\(osv.patchVersion)"
    }
}
