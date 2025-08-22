//
//  PBRateChart.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import SwiftUI
import Charts

struct PBRateChart: View {
    let data: [PBRateData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personal Best Rate")
                .font(.headline)
            
            if data.isEmpty {
                EmptyChartView(message: "No PB data available")
            } else {
                Chart(data) { pbData in
                    BarMark(
                        x: .value("Week", pbData.date, unit: .weekOfYear),
                        y: .value("PB Rate", pbData.pbRate * 100)
                    )
                    .foregroundStyle(Color.purple.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .weekOfYear)) { value in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month().day())
                    }
                }
                .chartYAxis {
                    AxisMarks { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let rate = value.as(Double.self) {
                                Text("\(Int(rate))%")
                            }
                        }
                    }
                }
                .chartYScale(domain: 0...100)
                .frame(height: 200)
                
                // Additional metrics
                HStack {
                    VStack(alignment: .leading) {
                        Text("Total PBs")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(data.reduce(0) { $0 + $1.pbCount })")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .center) {
                        Text("Avg PB Rate")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(Int(data.reduce(0) { $0 + $1.pbRate } / Double(data.count) * 100))%")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Total Attempts")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(data.reduce(0) { $0 + $1.totalAttempts })")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

#Preview {
    PBRateChart(data: [
        PBRateData(date: Date(), pbCount: 2, totalAttempts: 10, pbRate: 0.2),
        PBRateData(date: Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Date()) ?? Date(), pbCount: 3, totalAttempts: 12, pbRate: 0.25),
        PBRateData(date: Calendar.current.date(byAdding: .weekOfYear, value: -2, to: Date()) ?? Date(), pbCount: 1, totalAttempts: 8, pbRate: 0.125)
    ])
}
