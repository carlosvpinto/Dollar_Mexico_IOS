//
//  CalculatorTabView.swift
//  DollarMexico
//
import SwiftUI

struct CalculatorTabView: View {
    // ¡CAMBIO! Propiedades para recibir los datos y la acción.
    let bancoDeMexicoRate: DollarRate?
    let onReturnHome: () -> Void
    
    var body: some View {
        NavigationView {
            // Usamos el dato real si existe, si no, un placeholder mientras carga.
            CalculatorViewV2(
                rate: bancoDeMexicoRate ?? .placeholder,
                onClose: onReturnHome // Pasamos la acción de cierre.
            )
            .navigationTitle("Calculadora")
        }
    }
}
