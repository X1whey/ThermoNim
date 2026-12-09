import Foundation

struct MetricKitSummary: Equatable {
    let receivedMetricPayloadCount: Int
    let receivedDiagnosticPayloadCount: Int
    let lastPayloadDate: Date?

    static let waiting = MetricKitSummary(
        receivedMetricPayloadCount: 0,
        receivedDiagnosticPayloadCount: 0,
        lastPayloadDate: nil
    )
}
