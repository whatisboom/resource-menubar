import SwiftUI

struct ResourceRow: View {
    let title: String
    let value: String
    let percentage: Double?
    let sparklineData: [Double]
    var sparklineColor: Color = .accentColor
    var showProgressBar: Bool = true
    var showSparkline: Bool = true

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

            if showProgressBar, let percentage {
                ProgressView(value: min(percentage / 100.0, 1.0))
                    .tint(sparklineColor)
            }

            if showSparkline, !sparklineData.isEmpty {
                SparklineChart(data: sparklineData, color: sparklineColor)
                    .frame(height: 30)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 4)
    }
}
