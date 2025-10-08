//
//  BancoDeMexicoCardView.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/26/25.
//
import SwiftUI

struct BancoDeMexicoCardView: View {
    let rate: DollarRate
    
    var body: some View {
        VStack(spacing: 16) {
            // Sección superior: Logo y Títulos
            HStack(spacing: 16) {
                AsyncImage(url: URL(string: rate.image ?? "")) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 64, height: 64)
                .background(Color.white)
                .cornerRadius(8)
                
                VStack(alignment: .leading) {
                    Text(rate.name)
                        .font(.system(size: 20, weight: .bold))
                    Text("Actualizado: \(formatDate(rate.date))")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // Sección inferior: Compra y Venta
            HStack {
                PriceView(title: "Compra", value: rate.buy, color: .green)
                PriceView(title: "Venta", value: rate.sell, color: .red)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(radius: 4)
    }
    
    // Componente interno para no repetir código de precios
    private struct PriceView: View {
        let title: String
        let value: Double?
        let color: Color
        
        var body: some View {
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(color)
                Text(String(format: "%.4f", value ?? 0.0))
                    .font(.system(size: 24, weight: .bold))
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    // Función para formatear la fecha
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: dateString) {
            return date.formatted(date: .abbreviated, time: .shortened)
        }
        return "N/A"
    }
}
