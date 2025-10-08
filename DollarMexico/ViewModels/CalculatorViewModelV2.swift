//
//  CalculatorViewModelV2.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/26/25.
//
import Foundation

class CalculatorViewModelV2: ObservableObject {
    
    // --- ESTADO PRINCIPAL ---
    
    enum ConversionDirection {
        case usdToMxn
        case mxnToUsd
    }
    
    @Published var direction: ConversionDirection = .usdToMxn
    
    // ¡NUEVO! El valor inicial vuelve a ser una cadena vacía.
    // El TextField aparecerá vacío, tal como lo pediste.
    @Published var inputAmountString: String = ""
    
    let rate: DollarRate

    // --- INICIALIZADOR ---
    
    init(rate: DollarRate) {
        self.rate = rate
    }
    
    // --- ACCIONES ---
    
    func swapDirection() {
        direction = (direction == .usdToMxn) ? .mxnToUsd : .usdToMxn
        inputAmountString = ""
    }
    
    // --- LÓGICA DE CÁLCULO MEJORADA ---
    
    // ¡NUEVO! Esta es la clave de la nueva funcionalidad.
    /// Determina qué número usar para los cálculos.
    /// Si el campo de texto está vacío, usa `1.0` por defecto.
    /// Si el usuario ha escrito algo, usa ese valor (o `0.0` si no es un número válido).
    private var calculationAmount: Double {
        if inputAmountString.isEmpty {
            return 1.0
        } else {
            return Double(inputAmountString) ?? 0.0
        }
    }

    // --- PROPIEDADES COMPUTADAS PARA LA VISTA ---
    
    var isBuyRateAvailable: Bool {
        rate.buy != nil && (rate.buy ?? 0) > 0
    }
    
    var sourceFlag: String { direction == .usdToMxn ? "🇺🇸" : "🇲🇽" }
    var destinationFlag: String { direction == .usdToMxn ? "🇲🇽" : "🇺🇸" }
    var inputLabel: String { direction == .usdToMxn ? "Monto en Dolar" : "Monto en Pesos" }
    var resultCurrencyCode: String { direction == .usdToMxn ? "MXN" : "USD" }
    
    var compraResult: Double {
        // La guarda ahora solo necesita verificar si la tasa existe.
        guard isBuyRateAvailable, let buyRate = rate.buy else { return 0.0 }
        
        // ¡NUEVO! Usa la propiedad inteligente `calculationAmount`.
        let amount = calculationAmount
        
        switch direction {
        case .usdToMxn:
            return amount * buyRate
        case .mxnToUsd:
            return amount / buyRate
        }
    }
    
    var ventaResult: Double {
        guard rate.sell > 0 else { return 0.0 }
        
        // ¡NUEVO! Usa la propiedad inteligente `calculationAmount`.
        let amount = calculationAmount
        
        switch direction {
        case .usdToMxn:
            return amount * rate.sell
        case .mxnToUsd:
            return amount / rate.sell
        }
    }
}
