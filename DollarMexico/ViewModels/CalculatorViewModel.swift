//
//  CalculatorViewModel.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/26/25.
//
import Foundation
import Combine

class CalculatorViewModel: ObservableObject {
    // --- ESTADO ---
    enum TransactionType: String, CaseIterable {
        case buyDollars = "Comprar Dólares"
        case sellDollars = "Vender Dólares"
    }
    
    enum ActiveField { case mxn, usd }
    
    // Nuevo estado para controlar la UI
    enum UIDirection { case mxnOnTop, usdOnTop }
    
    let rate: DollarRate
    
    @Published var selectedTransaction: TransactionType = .buyDollars
    @Published var mxnAmountString = "100"
    @Published var usdAmountString = ""
    @Published var uiDirection: UIDirection = .mxnOnTop // ¡NUEVO ESTADO!
    
    var activeField: ActiveField = .mxn
    var isSellRateAvailable: Bool { rate.buy != nil && (rate.buy ?? 0) > 0 }
    
    private var cancellables = Set<AnyCancellable>()
    
    init(rate: DollarRate) {
        self.rate = rate
        if !isSellRateAvailable { self.selectedTransaction = .buyDollars }
        
        $mxnAmountString
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                if self?.activeField == .mxn { self?.recalculate(from: .mxn) }
            }
            .store(in: &cancellables)
            
        $usdAmountString
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                if self?.activeField == .usd { self?.recalculate(from: .usd) }
            }
            .store(in: &cancellables)
            
        $selectedTransaction
            .sink { [weak self] _ in
                guard let activeField = self?.activeField else { return }
                self?.recalculate(from: activeField)
            }
            .store(in: &cancellables)
            
        recalculate(from: .mxn)
    }
    
    // --- FUNCIÓN MEJORADA ---
        func swapUI() {
            // 1. Intercambiamos los valores de los montos
            let tempAmount = mxnAmountString
            mxnAmountString = usdAmountString
            usdAmountString = tempAmount
            
            // 2. Invertimos la dirección de la UI
            uiDirection = (uiDirection == .mxnOnTop) ? .usdOnTop : .mxnOnTop
            
            // 3. Actualizamos el campo activo para que coincida con la nueva entrada
            activeField = (uiDirection == .mxnOnTop) ? .mxn : .usd
        }
    
    private func recalculate(from source: ActiveField) {
   
        switch source {
        case .mxn:
            guard let mxnValue = Double(mxnAmountString) else {
                usdAmountString = ""
                return
            }
            if selectedTransaction == .buyDollars { // Comprar USD con MXN (usamos tasa de Venta del banco)
                let result = mxnValue / rate.sell
                usdAmountString = String(format: "%.2f", result)
            } else { // Obtener MXN vendiendo USD (cálculo inverso)
                guard let buyRate = rate.buy, buyRate > 0 else {
                    usdAmountString = "N/A"
                    return
                }
                let result = mxnValue / buyRate
                usdAmountString = String(format: "%.2f", result)
            }
            
        case .usd:
            guard let usdValue = Double(usdAmountString) else {
                mxnAmountString = ""
                return
            }
            if selectedTransaction == .buyDollars { // Cuántos MXN necesitas para comprar X USD (usamos Venta)
                let result = usdValue * rate.sell
                mxnAmountString = String(format: "%.2f", result)
            } else { // Cuántos MXN obtienes al vender X USD (usamos Compra)
                guard let buyRate = rate.buy, buyRate > 0 else {
                    mxnAmountString = "N/A"
                    return
                }
                let result = usdValue * buyRate
                mxnAmountString = String(format: "%.2f", result)
            }
        }
    }
    
    func clearFields() {
        mxnAmountString = "100"
        activeField = .mxn
        recalculate(from: .mxn)
    }
}
