import Foundation

/// Estimate availability is kept separate from measured or system-reported thermal state.
enum TemperatureEstimate: Equatable {
    case unavailable(reason: String)
    case estimated(celsius: ClosedRange<Double>, confidence: Confidence)

    enum Confidence: String, Equatable {
        case low
        case medium
        case high
    }
}
