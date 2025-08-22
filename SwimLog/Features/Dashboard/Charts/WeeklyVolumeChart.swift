//
//  WeeklyVolumeChart.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import SwiftUI
import Charts

struct WeeklyVolumeChart: View {
    let data: [WeeklyVolumeData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Volume")
                .font(.headline)
            
            if data.isEmpty {
                EmptyChartView(message: "No training data available")
            } else {
                Chart(data) { weekData in
                    BarMark(
                        x: .value("Week", weekData.week, unit: .weekOfYear),
                        y: .value("Distance", weekData.totalDistance)
                    )
                    .foregroundStyle(Color.blue.gradient)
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
                            if let distance = value.as(Double.self) {
                                Text("\(Int(distance))m")
                            }
                        }
                    }
                }
                .frame(height: 200)
                
                // Additional metrics
                HStack {
                    VStack(alignment: .leading) {
                        Text("Total Sessions")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(data.reduce(0) { $0 + $1.totalSessions })")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Total Distance")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(Int(data.reduce(0) { $0 + $1.totalDistance }))m")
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
    WeeklyVolumeChart(data: [
        WeeklyVolumeData(week: Date(), totalDistance: 2500, totalSessions: 3, averageRPE: 7.5, totalLoad: 187.5),
        WeeklyVolumeData(week: Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Date()) ?? Date(), totalDistance: 3000, totalSessions: 4, averageRPE: 8.0, totalLoad: 240.0)
    ])
}
