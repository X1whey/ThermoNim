import Combine
import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published private(set) var snapshot: DeviceSnapshot
    @Published private(set) var thermalHistory: [DeviceSnapshot] = []
    @Published private(set) var metrics: MetricKitSummary = .waiting

    private let deviceMonitor: DeviceMonitor
    private let metricKitMonitor: MetricKitMonitor
    private let estimator = TemperatureEstimator()

    var temperatureEstimate: TemperatureEstimate { estimator.estimate(from: snapshot) }

    init(deviceMonitor: DeviceMonitor? = nil, metricKitMonitor: MetricKitMonitor? = nil) {
        let deviceMonitor = deviceMonitor ?? DeviceMonitor()
        let metricKitMonitor = metricKitMonitor ?? MetricKitMonitor()
        self.deviceMonitor = deviceMonitor
        self.metricKitMonitor = metricKitMonitor
        self.snapshot = deviceMonitor.snapshot
        self.thermalHistory = deviceMonitor.thermalHistory
        deviceMonitor.start()

        deviceMonitor.$snapshot
            .receive(on: RunLoop.main)
            .sink { [weak self] value in Task { @MainActor in self?.snapshot = value } }
            .store(in: &cancellables)
        deviceMonitor.$thermalHistory
            .receive(on: RunLoop.main)
            .sink { [weak self] value in Task { @MainActor in self?.thermalHistory = value } }
            .store(in: &cancellables)
        metricKitMonitor.$summary
            .receive(on: RunLoop.main)
            .sink { [weak self] value in Task { @MainActor in self?.metrics = value } }
            .store(in: &cancellables)
    }

    private var cancellables = Set<AnyCancellable>()
}
