import Combine
import Foundation
import UIKit

@MainActor
final class DeviceMonitor: ObservableObject {
    @Published private(set) var snapshot: DeviceSnapshot
    @Published private(set) var thermalHistory: [DeviceSnapshot] = []

    private let device = UIDevice.current
    private var observers: [NSObjectProtocol] = []

    init() {
        snapshot = DeviceSnapshot(
            capturedAt: Date(),
            batteryLevel: nil,
            batteryState: .unknown,
            thermalState: Self.mapThermalState(ProcessInfo.processInfo.thermalState)
        )
    }

    func start() {
        device.isBatteryMonitoringEnabled = true
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: UIDevice.batteryLevelDidChangeNotification, object: device, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        })
        observers.append(center.addObserver(forName: UIDevice.batteryStateDidChangeNotification, object: device, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        })
        observers.append(center.addObserver(forName: ProcessInfo.thermalStateDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        })
        refresh()
    }

    func stop() {
        observers.forEach { NotificationCenter.default.removeObserver($0) }
        observers.removeAll()
        device.isBatteryMonitoringEnabled = false
    }

    func refresh() {
        let rawLevel = device.batteryLevel
        let level = rawLevel >= 0 ? Double(rawLevel) : nil
        let next = DeviceSnapshot(
            capturedAt: Date(),
            batteryLevel: level,
            batteryState: Self.mapBatteryState(device.batteryState),
            thermalState: Self.mapThermalState(ProcessInfo.processInfo.thermalState)
        )
        snapshot = next
        if thermalHistory.last?.thermalState != next.thermalState || thermalHistory.isEmpty {
            thermalHistory.append(next)
            if thermalHistory.count > 48 { thermalHistory.removeFirst(thermalHistory.count - 48) }
        }
    }

    private static func mapBatteryState(_ state: UIDevice.BatteryState) -> DeviceSnapshot.BatteryState {
        switch state {
        case .unplugged: return .unplugged
        case .charging: return .charging
        case .full: return .full
        case .unknown: return .unknown
        @unknown default: return .unknown
        }
    }

    private static func mapThermalState(_ state: ProcessInfo.ThermalState) -> DeviceSnapshot.ThermalState {
        switch state {
        case .nominal: return .nominal
        case .fair: return .fair
        case .serious: return .serious
        case .critical: return .critical
        @unknown default: return .unknown
        }
    }
}
