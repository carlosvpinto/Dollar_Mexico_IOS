//
//  Monitor.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/25/25.
//
import Foundation

// Renombramos el struct para que sea más específico a la API.
// "Codable" permite que se convierta de JSON a objeto Swift automáticamente.
// "Identifiable" es para que las listas de SwiftUI sepan identificar cada fila.
struct DollarRate: Codable, Identifiable {
    // Usamos "let" porque los datos no cambiarán una vez recibidos.
    let name: String
    let date: String
    let image: String?
    let buy: Double? // Usamos Double? (opcional) porque el JSON puede traer "null".
    let sell: Double
    
    // Como la API no nos da un "id", le decimos a SwiftUI que use el "name"
    // como identificador único para cada fila.
    var id: String { name }
    
    // Para que el decodificador de JSON funcione, los nombres de las propiedades
    // deben coincidir con las claves del JSON.
    
    // --- ¡AÑADE ESTE BLOQUE! ---
    // Creamos un dato de ejemplo estático que podemos usar en cualquier
    // parte de la app para Previews o mientras los datos reales cargan.
    static var placeholder: DollarRate {
        DollarRate(
            name: "Cargando...",
            date: "...",
            image: nil,
            buy: 18.00,
            sell: 20.00
        )
    }
    // --- FIN DEL BLOQUE A AÑADIR ---
}
