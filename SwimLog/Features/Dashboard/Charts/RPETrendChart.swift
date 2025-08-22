//
//  RPETrendChart.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import SwiftUI
import Charts

struct RPETrendChart: View {
    let data: [RPETrendData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("RPE Trend")
                .font(.headline)
            
            if data.isEmpty {
                EmptyChartView(message: "No RPE data available")
            } else {
                Chart(data) { rpeData in
                    LineMark(
                        x: .value("Date", rpeData.date),
                        y: .value("RPE", rpeData.averageRPE)
                    )
                    .foregroundStyle(Color.orange.gradient)
                    .lineStyle(StrokeStyle(lineWidth: 3))
                    
                    PointMark(
                        x: .value("Date", rpeData.date),
                        y: .value("RPE", rpeData.averageRPE)
                    )
                    .foregroundStyle(Color.orange)
                    .symbolSize(50)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { value in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month().day())
                    }
                }
                .chartYAxis {
                    AxisMarks { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let rpe = value.as(Double.self) {
                                Text(String(format: "%.1f", rpe))
                            }
                        }
                    }
                }
                .chartYScale(domain: 1...10)
                .frame(height: 200)
                
                // Additional metrics
                HStack {
                    VStack(alignment: .leading) {
                        Text("Avg RPE")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f", data.reduce(0) { $0 + $1.averageRPE } / Double(data.count)))
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .center) {
                        Text("Sessions")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(data.reduce(0) { $0 + $1.sessionCount })")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Total Load")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f", data.reduce(0) { $0 + $1.totalLoad }))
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
    RPETrendChart(data: [
        RPETrendData(date: Date(), averageRPE: 7.5, sessionCount: 1, totalLoad: 187.5),
        RPETrendData(date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(), averageRPE: 8.0, sessionCount: 1, totalLoad: 240.0),
        RPETrendData(date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(), averageRPE: 6.5, sessionCount: 1, totalLoad: 130.0)
    ])
}
