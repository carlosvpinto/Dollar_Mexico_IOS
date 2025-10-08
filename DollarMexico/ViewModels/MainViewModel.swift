//
//  MainViewModel.swift
//  DollarMexico
//
import Foundation
import Combine

@MainActor
class MainViewModel: ObservableObject {
    
    // --- PROPIEDADES PUBLICADAS PARA LA VISTA ---
    @Published var bancoDeMexicoRate: DollarRate?
    @Published var filteredRates: [DollarRate] = []
    @Published var searchText = ""
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var isConnected: Bool = true
    
    // --- PROPIEDADES PRIVADAS ---
    private var allOtherRates: [DollarRate] = []
    private var cancellables = Set<AnyCancellable>()
    private let networkMonitor: NetworkMonitor
    
    // --- INICIALIZADOR ---
    init(networkMonitor: NetworkMonitor) {
        self.networkMonitor = networkMonitor
        setupSearchSubscription()
        
        networkMonitor.$isConnected
            .receive(on: DispatchQueue.main)
            .assign(to: \.isConnected, on: self)
            .store(in: &cancellables)
        
        Task {
            await refreshData()
        }
    }
    
    // --- FUNCIÓN DE CARGA DE DATOS ---
    func refreshData() async {
        self.isLoading = true
        self.errorMessage = nil
        
        do {
            let allRates = try await NetworkService.shared.fetchDollarRates(using: networkMonitor)
            
            self.bancoDeMexicoRate = allRates.first { $0.name.contains("Banco de Mexico") }
            self.allOtherRates = allRates.filter { !$0.name.contains("Banco de Mexico") }
            self.filterInstitutions(with: self.searchText)
            
        } catch {
            print("Error en MainViewModel al obtener datos: \(error)")
            
            // --- ¡AQUÍ ESTÁ LA CORRECCIÓN! ---
            // Usamos `if case` para verificar si el `error` coincide con un caso específico del enum.
            // Esta es la forma correcta y segura de hacerlo en Swift.
            if case NetworkService.NetworkError.notConnectedToInternetAndNoCache = error {
                self.errorMessage = "Sin conexión a internet. No hay datos guardados."
            } else {
                // Para otros errores (o si hay cache), mostramos un mensaje más general.
                self.errorMessage = "No se pudo actualizar. Mostrando últimos datos disponibles."
            }
        }
        
        self.isLoading = false
    }
    
    // --- FUNCIONES DE FILTRADO (SIN CAMBIOS) ---
    private func setupSearchSubscription() {
        $searchText
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] searchText in
                self?.filterInstitutions(with: searchText)
            }
            .store(in: &cancellables)
    }
    
    private func filterInstitutions(with text: String) {
        if text.isEmpty {
            filteredRates = allOtherRates
        } else {
            filteredRates = allOtherRates.filter { $0.name.localizedCaseInsensitiveContains(text) }
        }
    }
}
