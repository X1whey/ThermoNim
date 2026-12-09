import Foundation

/// Conservative experimental estimator boundary. Public iOS APIs expose thermal pressure,
/// not a physical temperature sensor. Until a validated model has adequate inputs,
/// returning a numeric estimate would be misleading, so this implementation reports unavailable.
struct TemperatureEstimator {
    func estimate(from snapshot: DeviceSnapshot) -> TemperatureEstimate {
        .unavailable(reason: "iOS не предоставляет приложениям публичный датчик температуры. Недостаточно данных для проверенной оценки.")
    }
}
