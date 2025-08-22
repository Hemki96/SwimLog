//
//  ZoneDistributionChart.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import SwiftUI
import Charts

struct ZoneDistributionChart: View {
    let data: [ZoneDistributionData]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Zone Distribution")
                .font(.headline)
            
            if data.isEmpty {
                EmptyChartView(message: "No zone data available")
            } else {
                HStack {
                    // Pie Chart
                    Chart(data) { zoneData in
                        SectorMark(
                            angle: .value("Percentage", zoneData.percentage),
                            innerRadius: .ratio(0.5),
                            angularInset: 2
                        )
                        .foregroundStyle(by: .value("Zone", zoneData.zone.displayName))
                        .cornerRadius(4)
                    }
                    .chartForegroundStyleScale(domain: data.map { $0.zone.displayName }, range: data.map { Color.zoneColors[$0.zone] ?? .gray })
                    .frame(width: 150, height: 150)
                    
                    Spacer()
                    
                    // Legend
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(data) { zoneData in
                            HStack {
                                Circle()
                                    .fill(Color.zoneColors[zoneData.zone] ?? .gray)
                                    .frame(width: 12, height: 12)
                                
                                Text(zoneData.zone.displayName)
                                    .font(.caption)
                                
                                Spacer()
                                
                                Text("\(Int(zoneData.percentage))%")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                            }
                        }
                    }
                }
                
                // Summary stats
                HStack {
                    VStack(alignment: .leading) {
                        Text("Total Sets")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(data.reduce(0) { $0 + $1.count })")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Total Distance")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(Int(data.reduce(0) { $0 + $1.distance }))m")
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
    ZoneDistributionChart(data: [
        ZoneDistributionData(zone: .aerobic, count: 15, percentage: 50.0, distance: 3000),
        ZoneDistributionData(zone: .threshold, count: 8, percentage: 26.7, distance: 1600),
        ZoneDistributionData(zone: .anaerobic, count: 4, percentage: 13.3, distance: 800),
        ZoneDistributionData(zone: .recovery, count: 3, percentage: 10.0, distance: 600)
    ])
}
