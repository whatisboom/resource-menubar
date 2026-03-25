import SwiftUI

struct ResourceRow: View {
    let title: String
    let value: String
    let percentage: Double?
    let sparklineData: [Double]
    var sparklineColor: Color = .accentColor

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.headline)
                    .fontWeight(.medium)
                Spacer()
                Text(value)
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.secondary)
            }

            if let percentage {
                ProgressView(value: min(percentage / 100.0, 1.0))
                    .tint(progressColor(for: percentage))
            }

            if !sparklineData.isEmpty {
                SparklineChart(data: sparklineData, color: sparklineColor)
                    .frame(height: 30)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 4)
    }

    private func progressColor(for percentage: Double) -> Color {
        switch percentage {
        case 0..<60: .green
        case 60..<85: .yellow
        default: .red
        }
    }
}
