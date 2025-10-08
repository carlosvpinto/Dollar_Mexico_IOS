//
//  CalculatorViewV2.swift
//  DollarMexico
//
import SwiftUI

struct CalculatorViewV2: View {
    @StateObject private var viewModel: CalculatorViewModelV2
    @FocusState private var isInputActive: Bool
    
    // Para el botón de cerrar
    @Environment(\.dismiss) private var dismiss
    let onClose: (() -> Void)? // ¡CAMBIO! Una acción opcional para cerrar.
    
    @Namespace private var animation
    
    private let numberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 4
        return formatter
    }()
    
    // ¡CAMBIO! El init ahora acepta la acción `onClose`.
    init(rate: DollarRate, onClose: (() -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: CalculatorViewModelV2(rate: rate))
        self.onClose = onClose
    }
    
    var body: some View {
        ZStack {
            // ¡CAMBIO! Color de fondo adaptable.
            Color(.systemBackground).edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 25) {
                // ... (El encabezado no cambia) ...
                VStack {
                    AsyncImage(url: URL(string: viewModel.rate.image ?? "")) { $0.resizable().scaledToFit() }
                    placeholder: { Circle().fill(Color.white.opacity(0.1)) }
                    .frame(width: 80, height: 80)
                    .clipShape(Circle())
                    
                    Text(viewModel.rate.name)
                        .font(.title2).fontWeight(.bold).foregroundColor(.primary) // Color de texto adaptable
                }

                HStack(spacing: 20) {
                    // ... (La animación de banderas no cambia) ...
                    if viewModel.direction == .usdToMxn {
                        Text("🇺🇸").font(.largeTitle).matchedGeometryEffect(id: "source", in: animation)
                        swapButton()
                        Text("🇲🇽").font(.largeTitle).matchedGeometryEffect(id: "destination", in: animation)
                    } else {
                        Text("🇲🇽").font(.largeTitle).matchedGeometryEffect(id: "source", in: animation)
                        swapButton()
                        Text("🇺🇸").font(.largeTitle).matchedGeometryEffect(id: "destination", in: animation)
                    }
                }
                
                HStack {
                    Text("$").font(.title).foregroundColor(.primary) // Color de texto adaptable
                    TextField(viewModel.inputLabel, text: $viewModel.inputAmountString)
                        .font(.title)
                        .keyboardType(.decimalPad)
                        .foregroundColor(.primary) // Color de texto adaptable
                        .focused($isInputActive)
                }
                .padding()
                .background(Color(.secondarySystemBackground)) // ¡CAMBIO! Color de fondo adaptable.
                .cornerRadius(10)
                
                HStack(spacing: 15) {
                    if viewModel.isBuyRateAvailable {
                        InfoBoxV2(
                            title: "Total Compra:", value: viewModel.compraResult,
                            color: .green, currencyCode: viewModel.resultCurrencyCode,
                            formatter: numberFormatter
                        )
                    }
                    InfoBoxV2(
                        title: "Total Venta:", value: viewModel.ventaResult,
                        color: .red, currencyCode: viewModel.resultCurrencyCode,
                        formatter: numberFormatter
                    )
                }
                
                Text("Fecha Act.: \(viewModel.rate.date)")
                    .font(.footnote).foregroundColor(.secondary) // Color de texto adaptable
                
                Spacer()
                
                Button(action: {
                    // ¡CAMBIO! Lógica de cierre dual.
                    if let onClose {
                        onClose() // Usa la acción personalizada si existe (para el TabView).
                    } else {
                        dismiss() // Usa el dismiss normal si no (para la navegación).
                    }
                }) {
                    Text("CERRAR")
                        .fontWeight(.bold)
                        .foregroundColor(Color(.systemBackground)) // Color de texto adaptable (contraste)
                        .frame(maxWidth: .infinity).padding().background(Color.green).cornerRadius(10)
                }
            }
            .padding()
        }
        .onTapGesture { isInputActive = false }
    }
    
    @ViewBuilder
    private func swapButton() -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                viewModel.swapDirection()
            }
        }) {
            Image(systemName: "arrow.left.arrow.right.circle.fill")
                .font(.title)
                .foregroundColor(.green)
                .rotationEffect(.degrees(viewModel.direction == .usdToMxn ? 0 : 180))
        }
    }
}

// ¡CAMBIO! La sub-vista también necesita colores adaptables.
struct InfoBoxV2: View {
    let title: String, value: Double, color: Color, currencyCode: String, formatter: NumberFormatter
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title).font(.headline).foregroundColor(.primary) // adaptable
            Text(formatter.string(from: NSNumber(value: value)) ?? "0.00")
                .font(.system(size: 28, weight: .bold)).lineLimit(1).minimumScaleFactor(0.8)
                .foregroundColor(color)
            Text(currencyCode).font(.subheadline).foregroundColor(.secondary) // adaptable
        }
        .frame(maxWidth: .infinity, minHeight: 120)
        .padding(.horizontal, 5)
        .background(Color(.secondarySystemBackground)) // adaptable
        .cornerRadius(10)
    }
}
