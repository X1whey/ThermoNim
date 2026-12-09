import SwiftUI

struct ThermalHistoryChart: View {
    let samples: [DeviceSnapshot]

    private let levels: [DeviceSnapshot.ThermalState: CGFloat] = [
        .nominal: 0.12, .fair: 0.38, .serious: 0.67, .critical: 0.91, .unknown: 0.12
    ]

    var body: some View {
        GeometryReader { geometry in
            let points = makePoints(in: geometry.size)
            ZStack {
                VStack {
                    ForEach(0..<3) { _ in
                        Rectangle().fill(.white.opacity(0.08)).frame(height: 1)
                        Spacer(minLength: 0)
                    }
                }
                if points.count > 1 {
                    Path { path in
                        path.addLines(points)
                    }
                    .stroke(
                        LinearGradient(colors: [.cyan.opacity(0.6), .mint], startPoint: .leading, endPoint: .trailing),
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                    )
                    .shadow(color: .cyan.opacity(0.25), radius: 8)
                    .animation(.easeInOut(duration: 0.45), value: samples.count)
                    ForEach(points.indices, id: \.self) { index in
                        Circle().fill(.mint).frame(width: 6, height: 6).position(points[index])
                    }
                } else if let point = points.first {
                    Circle().fill(.mint).frame(width: 7, height: 7).position(point)
                }
            }
        }
        .frame(height: 82)
        .accessibilityLabel("График зафиксированных изменений системного thermal state")
    }

    private func makePoints(in size: CGSize) -> [CGPoint] {
        guard !samples.isEmpty else { return [] }
        let inset: CGFloat = 5
        return samples.enumerated().map { index, sample in
            let x = samples.count == 1 ? size.width / 2 : inset + (size.width - inset * 2) * CGFloat(index) / CGFloat(samples.count - 1)
            let level = levels[sample.thermalState, default: 0.12]
            return CGPoint(x: x, y: size.height - inset - (size.height - inset * 2) * level)
        }
    }
}
