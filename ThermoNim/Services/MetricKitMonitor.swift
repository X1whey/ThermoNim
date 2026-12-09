import Combine
import Foundation
import MetricKit

final class MetricKitMonitor: NSObject, ObservableObject, MXMetricManagerSubscriber {
    @Published private(set) var summary: MetricKitSummary = .waiting

    override init() {
        super.init()
        MXMetricManager.shared.add(self)
    }

    deinit {
        MXMetricManager.shared.remove(self)
    }

    func didReceive(_ payloads: [MXMetricPayload]) {
        guard !payloads.isEmpty else { return }
        let latestDate = payloads.map(\.timeStampEnd).max()
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.summary = MetricKitSummary(
                receivedMetricPayloadCount: self.summary.receivedMetricPayloadCount + payloads.count,
                receivedDiagnosticPayloadCount: self.summary.receivedDiagnosticPayloadCount,
                lastPayloadDate: latestDate ?? self.summary.lastPayloadDate
            )
        }
    }

    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        guard !payloads.isEmpty else { return }
        let latestDate = payloads.map(\.timeStampEnd).max()
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.summary = MetricKitSummary(
                receivedMetricPayloadCount: self.summary.receivedMetricPayloadCount,
                receivedDiagnosticPayloadCount: self.summary.receivedDiagnosticPayloadCount + payloads.count,
                lastPayloadDate: latestDate ?? self.summary.lastPayloadDate
            )
        }
    }
}
