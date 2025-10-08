//
//  AppTabView.swift
//  DollarMexico
//
import SwiftUI

struct AppTabView: View {
    // ¡CAMBIO! Enum para identificar las pestañas de forma segura.
    enum Tab {
        case inicio, calculadora, graficos, notificaciones
    }
    
    // ¡CAMBIO! Estado para controlar la pestaña seleccionada.
    @State private var selectedTab: Tab = .inicio
    
    // ¡CAMBIO! El AppTabView ahora es dueño del ViewModel para compartir sus datos.
    @StateObject private var mainViewModel: MainViewModel
    
    // Recibimos el monitor de red para pasárselo al ViewModel.
    init(networkMonitor: NetworkMonitor) {
        _mainViewModel = StateObject(wrappedValue: MainViewModel(networkMonitor: networkMonitor))
    }
    
    var body: some View {
        // ¡CAMBIO! La TabView ahora está vinculada al estado `selectedTab`.
        TabView(selection: $selectedTab) {
            
            MainView(viewModel: mainViewModel)
                .tabItem { Label("Inicio", systemImage: "house.fill") }
                .tag(Tab.inicio) // Asignamos una etiqueta a cada pestaña.
            
            // ¡CAMBIO! Pasamos los datos reales y la acción de "cerrar" a la calculadora.
            CalculatorTabView(
                bancoDeMexicoRate: mainViewModel.bancoDeMexicoRate,
                onReturnHome: {
                    selectedTab = .inicio // La acción es cambiar de pestaña.
                }
            )
            .tabItem { Label("Calculadora", systemImage: "plus.slash.minus") }
            .tag(Tab.calculadora)
            
            ChartsTabView()
                .tabItem { Label("Gráficos", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(Tab.graficos)
            
            NotificationsTabView()
                .tabItem { Label("Notificaciones", systemImage: "bell.fill") }
                .tag(Tab.notificaciones)
        }
        .accentColor(.green)
    }
}
