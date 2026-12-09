import Foundation

struct DeviceSnapshot: Equatable {
    let capturedAt: Date
    let batteryLevel: Double?
    let batteryState: BatteryState
    let thermalState: ThermalState

    enum BatteryState: Equatable, Hashable {
        case unknown
        case unplugged
        case charging
        case full
    }

    enum ThermalState: Equatable, Hashable {
        case nominal
        case fair
        case serious
        case critical
        case unknown

        var severity: Int {
            switch self {
            case .nominal: 0
            case .fair: 1
            case .serious: 2
            case .critical: 3
            case .unknown: 0
            }
        }
    }
}
