//
//  AttendanceChart.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import SwiftUI
import Charts

struct AttendanceChart: View {
    let data: [AttendanceData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Attendance Rate")
                .font(.headline)
            
            if data.isEmpty {
                EmptyChartView(message: "No attendance data available")
            } else {
                Chart(data) { attendanceData in
                    BarMark(
                        x: .value("Date", attendanceData.date),
                        y: .value("Attendance Rate", attendanceData.attendanceRate * 100)
                    )
                    .foregroundStyle(Color.green.gradient)
                    .cornerRadius(4)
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
                        Text("Avg Attendance")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(Int(data.reduce(0) { $0 + $1.attendanceRate } / Double(data.count) * 100))%")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .center) {
                        Text("Total Sessions")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(data.count)")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Total Present")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(data.reduce(0) { $0 + $1.presentCount })")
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
    AttendanceChart(data: [
        AttendanceData(date: Date(), presentCount: 8, totalCount: 10, attendanceRate: 0.8),
        AttendanceData(date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(), presentCount: 9, totalCount: 10, attendanceRate: 0.9),
        AttendanceData(date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(), presentCount: 7, totalCount: 10, attendanceRate: 0.7)
    ])
}
