//
//  ChartsTabView.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 9/14/25.
//
//
//  ChartsTabView.swift
//  DollarMexico
//
import SwiftUI

struct ChartsTabView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                Text("Gráficos")
                    .font(.largeTitle)
                Text("Esta sección mostrará gráficos históricos del dólar.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .navigationTitle("Gráficos")
        }
    }
}
