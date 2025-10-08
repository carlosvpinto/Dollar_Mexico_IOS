//
//  CalculatorView.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/26/25.
//
import SwiftUI

struct CalculatorView: View {
    @StateObject private var viewModel: CalculatorViewModel
    @FocusState private var focusedField: CalculatorViewModel.ActiveField?
    
    init(rate: DollarRate) {
        _viewModel = StateObject(wrappedValue: CalculatorViewModel(rate: rate))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                InstitutionHeaderView(rate: viewModel.rate)
                
                VStack(spacing: 16) {
                    Picker("Tipo de Transacción", selection: $viewModel.selectedTransaction) {
                        Text("Comprar Dólares").tag(CalculatorViewModel.TransactionType.buyDollars)
                        Text("Vender Dólares").tag(CalculatorViewModel.TransactionType.sellDollars)
                    }
                    .pickerStyle(.segmented)
                    .disabled(!viewModel.isSellRateAvailable)
                    
                    // --- INICIO DE LA LÓGICA DE INTERCAMBIO VISUAL ---
                    
                    // Mostramos las vistas de moneda basándonos en la dirección de la UI
                    if viewModel.uiDirection == .mxnOnTop {
                        CurrencyInputView(
                            currencyName: "Pesos Mexicanos",
                            currencyCode: "MXN",
                            flag: "🇲🇽",
                            amountString: $viewModel.mxnAmountString,
                            isFocused: focusedField == .mxn
                        )
                        .focused($focusedField, equals: .mxn)
                    } else {
                        CurrencyInputView(
                            currencyName: "Dólares Americanos",
                            currencyCode: "USD",
                            flag: "🇺🇸",
                            amountString: $viewModel.usdAmountString,
                            isFocused: focusedField == .usd
                        )
                        .focused($focusedField, equals: .usd)
                    }
                    
                    // Botón funcional con rotación animada
                    Button(action: {
                        // Envolvemos la acción en un bloque de animación
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                            viewModel.swapUI()
                        }
                    }) {
                        Image(systemName: "arrow.up.arrow.down.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.accentColor)
                            // La rotación depende del estado de la UI
                            .rotationEffect(.degrees(viewModel.uiDirection == .mxnOnTop ? 0 : 180))
                    }
                    .buttonStyle(.plain)
                    
                    if viewModel.uiDirection == .mxnOnTop {
                        CurrencyInputView(
                            currencyName: "Dólares Americanos",
                            currencyCode: "USD",
                            flag: "🇺🇸",
                            amountString: $viewModel.usdAmountString,
                            isFocused: focusedField == .usd
                        )
                        .focused($focusedField, equals: .usd)
                    } else {
                        CurrencyInputView(
                            currencyName: "Pesos Mexicanos",
                            currencyCode: "MXN",
                            flag: "🇲🇽",
                            amountString: $viewModel.mxnAmountString,
                            isFocused: focusedField == .mxn
                        )
                        .focused($focusedField, equals: .mxn)
                    }
                    
                    // --- FIN DE LA LÓGICA DE INTERCAMBIO VISUAL ---
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
                
                ConversionRateView(rate: viewModel.rate)
                
                Button(action: {
                    viewModel.clearFields()
                    focusedField = nil
                }) {
                    Label("Limpiar", systemImage: "xmark.circle")
                }
                .buttonStyle(.bordered)
                .tint(.secondary)
                
                Spacer()
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Calculadora")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: focusedField) { _, newFocus in
            if let newFocus = newFocus {
                viewModel.activeField = newFocus
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Listo") { focusedField = nil }
            }
        }
    }
}

struct InstitutionHeaderView: View {
    let rate: DollarRate
    
    var body: some View {
        VStack {
            AsyncImage(url: URL(string: rate.image ?? "")) { $0.resizable().scaledToFit() }
                placeholder: { ProgressView() }
                .frame(width: 80, height: 80)
                .background(Color.white.opacity(0.1))
                .clipShape(Circle())
            
            Text(rate.name)
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            HStack {
                Text("Compra: \(String(format: "%.2f", rate.buy ?? 0.0))")
                    .foregroundColor(.green)
                Spacer()
                Text("Venta: \(String(format: "%.2f", rate.sell))")
                    .foregroundColor(.red)
            }
            .font(.subheadline)
            .fontWeight(.semibold)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

// Vista para el campo de entrada editable
struct CurrencyInputView: View {
    let currencyName: String
    let currencyCode: String
    let flag: String
    @Binding var amountString: String
    let isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(currencyName)
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack {
                Text(flag)
                    .font(.largeTitle)
                
                TextField("Monto", text: $amountString)
                    .font(.system(size: 36, weight: .bold))
                    .keyboardType(.decimalPad)
                    .foregroundColor(isFocused ? .primary : .secondary)
                
                Text(currencyCode)
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// Vista para el campo de resultado (solo texto)
struct CurrencyResultView: View {
    let currencyName: String
    let currencyCode: String
    let flag: String
    let amountString: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(currencyName)
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack {
                Text(flag)
                    .font(.largeTitle)
                
                Text(amountString)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.secondary)
                    // Añadimos un placeholder si el resultado está vacío
                    .overlay(
                        Text("0.00")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Color(.systemGray4))
                            .opacity(amountString.isEmpty ? 1 : 0)
                    )
                
                Spacer()
                
                Text(currencyCode)
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// Vista que muestra la tasa de cambio detallada
struct ConversionRateView: View {
    let rate: DollarRate
    
    var body: some View {
        VStack {
            Text("Tasa de cambio actual:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            if let buyRate = rate.buy, buyRate > 0 {
                Text("1 USD = \(String(format: "%.4f", buyRate)) MXN")
                    .fontWeight(.semibold)
            }
            
            Text("1 MXN = \(String(format: "%.4f", 1 / rate.sell)) USD")
                .fontWeight(.semibold)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

// --- Preview para Desarrollo en Xcode ---
struct CalculatorView_Previews: PreviewProvider {
    static var previews: some View {
        // Ejemplo 1: Tasa con compra y venta
        let sampleRateWithBuy = DollarRate(name: "Inbursa", date: "", image: nil, buy: 18.3, sell: 19.3)
        // Ejemplo 2: Tasa SIN compra (null)
        let sampleRateWithoutBuy = DollarRate(name: "Pagos de Obligaciones", date: "", image: nil, buy: nil, sell: 18.77)

        NavigationView {
            CalculatorView(rate: sampleRateWithBuy)
                .previewDisplayName("Con Tasa de Compra")
        }
        
        NavigationView {
            CalculatorView(rate: sampleRateWithoutBuy)
                .previewDisplayName("Sin Tasa de Compra")
        }
    }
}
