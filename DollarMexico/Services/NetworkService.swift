//
//  NetworkService.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/25/25.
//
//
//  NetworkService.swift
//  DollarMexico
//
import Foundation

actor NetworkService {
    
    static let shared = NetworkService()
    
    // --- NUEVO: Clave para guardar y leer los datos en la memoria del dispositivo ---
    private let cacheKey = "dollarRatesCache"
    
    enum NetworkError: Error {
        case invalidURL
        case badResponse
        case decodingError(Error)
        // --- NUEVO: Un error específico para cuando no hay ni conexión ni cache ---
        case notConnectedToInternetAndNoCache
    }
    
    // --- NUEVO: Función para Guardar en Cache ---
    /// Codifica y guarda la lista de tasas en UserDefaults.
    private func saveToCache(_ rates: [DollarRate]) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601 // Usamos la misma estrategia para guardar
        
        do {
            let data = try encoder.encode(rates)
            UserDefaults.standard.set(data, forKey: cacheKey)
            print("Datos guardados en cache exitosamente.")
        } catch {
            print("Error al guardar en cache: \(error)")
        }
    }
    
    // --- NUEVO: Función para Cargar desde Cache ---
    /// Lee y decodifica la lista de tasas desde UserDefaults.
    private func loadFromCache() -> [DollarRate]? {
        guard let data = UserDefaults.standard.data(forKey: cacheKey) else {
            print("No se encontró cache.")
            return nil
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601 // Usamos la misma estrategia para leer
        
        do {
            let rates = try decoder.decode([DollarRate].self, from: data)
            print("Datos cargados desde cache exitosamente.")
            return rates
        } catch {
            print("Error al cargar desde cache: \(error)")
            return nil
        }
    }
    
    // --- FUNCIÓN PRINCIPAL MODIFICADA ---
    /// Busca las tasas de cambio. Ahora requiere un monitor de red.
    /// 1. Si hay internet, actualiza desde la API, guarda en cache y vibra.
    /// 2. Si la API falla, intenta devolver el cache.
    /// 3. Si no hay internet, devuelve el cache.
    func fetchDollarRates(using networkMonitor: NetworkMonitor) async throws -> [DollarRate] {
        
        // --- NUEVO: Lógica Offline ---
        // Si no hay conexión, intentamos servir desde el cache.
        if !networkMonitor.isConnected {
            print("Sin conexión a internet. Intentando cargar desde cache...")
            if let cachedRates = loadFromCache() {
                return cachedRates
            } else {
                // No hay ni internet ni cache, lanzamos un error claro.
                throw NetworkError.notConnectedToInternetAndNoCache
            }
        }
        
        // --- Lógica Online (con fallback a cache) ---
        print("Hay conexión. Intentando actualizar desde la API...")
        guard let url = URL(string: "https://pacific-hollows-66764-06a9a97307e2.herokuapp.com/dollar") else {
            throw NetworkError.invalidURL
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw NetworkError.badResponse
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            
            let rates = try decoder.decode([DollarRate].self, from: data)
            
            // --- NUEVO: Éxito en la red ---
            saveToCache(rates)                   // Guardamos la respuesta fresca.
            HapticManager.shared.notifySuccess() // Vibramos para notificar el éxito.
            
            return rates
            
        } catch {
            // --- NUEVO: Fallo en la red ---
            print("Falló la actualización desde la API: \(error.localizedDescription). Intentando usar cache como fallback.")
            HapticManager.shared.notifyFailure() // Vibramos para notificar el fallo.
            
            // Si la red falla por cualquier motivo, intentamos devolver el último
            // dato bueno que teníamos guardado.
            if let cachedRates = loadFromCache() {
                return cachedRates
            } else {
                // Si la red falla y NUNCA hemos guardado nada, entonces sí lanzamos el error.
                throw error
            }
        }
    }
}
