import Logging

public enum ErrorEvent {
    case donationFailed(any Error)

    public var message: Logger.Message {
        switch self {
        case .donationFailed:
            "Donation failed."
        }
    }

    public var metadata: Logger.Metadata? {
        switch self {
        case let .donationFailed(error):
            ["cause": "\(error.localizedDescription)"]
        }
    }
}
