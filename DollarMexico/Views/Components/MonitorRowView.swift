//
//  MonitorRowView.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/16/25.
//

import SwiftUI

struct MonitorRowView: View {
    let rate: DollarRate
    
    var body: some View {
        HStack(spacing: 12) {
            // "AsyncImage" carga la imagen desde la URL de forma asíncrona.
            Group {
                // Verificamos si la URL existe y es válida
                if let imageUrlString = rate.image, let url = URL(string: imageUrlString) {
                    AsyncImage(url: url) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                } else {
                    // Si no hay URL, mostramos una imagen de reemplazo
                    Image(systemName: "photo.on.rectangle.angled")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.gray)
                }
            }
            .frame(width: 50, height: 50)
            .clipShape(Circle())

            VStack(alignment: .leading) {
                Text(rate.name)
                    .fontWeight(.bold)
                    .lineLimit(1) // Evita que el texto se parta en dos líneas
                Text(formatDate(rate.date)) // Usamos una función para formatear la fecha
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Mostramos los precios de compra y venta.
            // Usamos "?? 0" para manejar los valores nulos (null).
            VStack(alignment: .trailing) {
                Text(String(format: "Venta: %.2f", rate.sell))
                    .foregroundColor(.red)
                Text(String(format: "Compra: %.2f", rate.buy ?? 0.0))
                    .foregroundColor(.green)
            }
            .font(.footnote)
            .fontWeight(.semibold)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
    
    // Función para hacer la fecha más legible.
    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: dateString) {
            return date.formatted(date: .abbreviated, time: .shortened)
        }
        return "Fecha inválida"
    }
}
