import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel

    init(viewModel: DashboardViewModel = DashboardViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.035, green: 0.065, blue: 0.12), Color(red: 0.025, green: 0.035, blue: 0.075), .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    batteryCard
                    thermalCard
                    estimateCard
                    metricsCard
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 28)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
        .animation(.easeInOut(duration: 0.35), value: viewModel.snapshot)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text("THERMONIM")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .tracking(2.8)
                    .foregroundStyle(.cyan.opacity(0.86))
                Text("Состояние устройства")
                    .font(.system(size: 29, weight: .semibold, design: .rounded))
                    .tracking(-0.7)
            }
            Spacer(minLength: 8)
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(.mint)
                .frame(width: 46, height: 46)
                .background(.white.opacity(0.07), in: Circle())
                .overlay(Circle().stroke(.white.opacity(0.12), lineWidth: 1))
                .accessibilityHidden(true)
        }
        .padding(.vertical, 8)
    }

    private var batteryCard: some View {
        GlassCard {
            HStack(spacing: 18) {
                ZStack {
                    Circle().stroke(.white.opacity(0.10), lineWidth: 7)
                    if let level = viewModel.snapshot.batteryLevel {
                        Circle()
                            .trim(from: 0, to: level)
                            .stroke(AngularGradient(colors: [.cyan, .mint], center: .center), style: StrokeStyle(lineWidth: 7, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut(duration: 0.55), value: level)
                    }
                    Image(systemName: batterySymbol)
                        .font(.system(size: 21, weight: .medium))
                        .foregroundStyle(.mint)
                }
                .frame(width: 68, height: 68)
                VStack(alignment: .leading, spacing: 5) {
                    Text("БАТАРЕЯ")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(1.4)
                        .foregroundStyle(.white.opacity(0.52))
                    Text(viewModel.snapshot.batteryLevel.map { "\(Int(($0 * 100).rounded()))%" } ?? "Недоступно")
                        .font(.system(size: 27, weight: .semibold, design: .rounded).monospacedDigit())
                        .contentTransition(.numericText())
                    Text(batteryStateTitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.white.opacity(0.62))
                }
                Spacer(minLength: 0)
                Image(systemName: "bolt.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(viewModel.snapshot.batteryState == .charging ? .yellow : .clear)
            }
        }
    }

    private var thermalCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 13) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("THERMAL STATE")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1.4)
                            .foregroundStyle(.white.opacity(0.52))
                        Text(thermalTitle)
                            .font(.system(size: 23, weight: .semibold, design: .rounded))
                            .contentTransition(.opacity)
                    }
                    Spacer()
                    Text("СИСТЕМНЫЙ СТАТУС")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(.mint.opacity(0.9))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(.mint.opacity(0.10), in: Capsule())
                }
                ThermalHistoryChart(samples: viewModel.thermalHistory)
                HStack {
                    Text("История изменений с запуска")
                    Spacer()
                    Text(viewModel.thermalHistory.isEmpty ? "Нет данных" : "\(viewModel.thermalHistory.count) наблюд.")
                        .monospacedDigit()
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.45))
            }
        }
    }

    private var estimateCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 8) {
                    Image(systemName: "thermometer.medium")
                        .foregroundStyle(.orange.opacity(0.9))
                    Text("ESTIMATED TEMPERATURE")
                        .tracking(1.1)
                        .foregroundStyle(.white.opacity(0.62))
                    Spacer()
                    Text("ЭКСПЕРИМЕНТАЛЬНО")
                        .font(.system(size: 8, weight: .bold))
                        .tracking(0.7)
                        .foregroundStyle(.orange.opacity(0.9))
                }
                .font(.system(size: 10, weight: .semibold))
                switch viewModel.temperatureEstimate {
                case .unavailable(let reason):
                    Text("Недостаточно данных")
                        .font(.system(size: 19, weight: .semibold, design: .rounded))
                    Text(reason)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.54))
                        .fixedSize(horizontal: false, vertical: true)
                case .estimated(let range, let confidence):
                    Text(String(format: "%.1f–%.1f °C", range.lowerBound, range.upperBound))
                        .font(.system(size: 23, weight: .semibold, design: .rounded).monospacedDigit())
                    Text("Расчётная оценка · уверенность: \(confidenceLabel(confidence))")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.54))
                }
            }
        }
    }

    private var metricsCard: some View {
        GlassCard {
            HStack(alignment: .top, spacing: 13) {
                Image(systemName: "waveform.path")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.cyan)
                    .frame(width: 36, height: 36)
                    .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                VStack(alignment: .leading, spacing: 5) {
                    Text("MetricKit")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                    if let date = viewModel.metrics.lastPayloadDate {
                        Text("Получена системная метрика · \(date.formatted(date: .abbreviated, time: .shortened))")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.57))
                        Text("MetricKit: \(viewModel.metrics.receivedMetricPayloadCount) метрик · \(viewModel.metrics.receivedDiagnosticPayloadCount) диагностик")
                            .font(.system(size: 11, weight: .medium).monospacedDigit())
                            .foregroundStyle(.white.opacity(0.43))
                    } else {
                        Text("Ожидание диагностических данных iOS")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.57))
                        Text("MetricKit доставляет их периодически; данные температуры не предоставляет.")
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.43))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private var footer: some View {
        HStack(spacing: 5) {
            Circle().fill(.mint.opacity(0.8)).frame(width: 5, height: 5)
            Text("Обновлено \(viewModel.snapshot.capturedAt.formatted(date: .omitted, time: .shortened))")
            Spacer()
            Text("Только публичные API iOS")
        }
        .font(.system(size: 10, weight: .medium))
        .foregroundStyle(.white.opacity(0.38))
        .padding(.horizontal, 3)
    }

    private var batterySymbol: String {
        guard let level = viewModel.snapshot.batteryLevel else { return "battery.0" }
        if viewModel.snapshot.batteryState == .charging { return "battery.100percent" }
        switch level {
        case 0..<0.25: return "battery.25percent"
        case 0.25..<0.6: return "battery.50percent"
        case 0.6..<0.9: return "battery.75percent"
        default: return "battery.100percent"
        }
    }

    private var batteryStateTitle: String {
        switch viewModel.snapshot.batteryState {
        case .unknown: return "Состояние недоступно"
        case .unplugged: return "Не заряжается"
        case .charging: return "Заряжается"
        case .full: return "Заряжена"
        }
    }

    private var thermalTitle: String {
        switch viewModel.snapshot.thermalState {
        case .nominal: return "Нормальный"
        case .fair: return "Повышенный"
        case .serious: return "Серьёзный"
        case .critical: return "Критический"
        case .unknown: return "Недоступно"
        }
    }

    private func confidenceLabel(_ confidence: TemperatureEstimate.Confidence) -> String {
        switch confidence {
        case .low: return "низкая"
        case .medium: return "средняя"
        case .high: return "высокая"
        }
    }
}
