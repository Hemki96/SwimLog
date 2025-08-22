//
//  EmptyChartView.swift
//  SwimLog
//
//  Created by Christian Hemker on 21.08.25.
//

import SwiftUI

struct EmptyChartView: View {
    let message: String
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 40))
                .foregroundColor(.secondary)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    EmptyChartView(message: "No data available for the selected period")
}
