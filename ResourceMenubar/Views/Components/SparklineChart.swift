import SwiftUI
import Charts

struct SparklineChart: View {
    let data: [Double]
    var color: Color = .accentColor

    var body: some View {
        Chart(Array(data.enumerated()), id: \.offset) { index, value in
            LineMark(
                x: .value("Index", index),
                y: .value("Value", value)
            )
            .foregroundStyle(color)
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartLegend(.hidden)
        .frame(width: 40, height: 14)
    }
}
