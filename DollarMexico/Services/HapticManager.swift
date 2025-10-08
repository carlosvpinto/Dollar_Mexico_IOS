//
//  HapticManager.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/27/25.
//
import UIKit

// Un gestor simple para centralizar y facilitar el uso de feedback háptico.
class HapticManager {
    
    // Usamos un Singleton para tener una única instancia compartida en toda la app.
    static let shared = HapticManager()
    
    // Preparamos los generadores de vibración.
    private let successGenerator = UINotificationFeedbackGenerator()
    private let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    
    private init() { }
    
    /// Vibra para indicar que una operación fue exitosa.
    /// Es una vibración corta y nítida.
    func notifySuccess() {
        successGenerator.notificationOccurred(.success)
    }
    
    /// Vibra para indicar que una operación falló.
    /// Es una vibración más pronunciada para llamar la atención.
    func notifyFailure() {
        successGenerator.notificationOccurred(.error)
    }
    
    /// Una vibración de impacto medio, útil para confirmaciones simples.
    func impact() {
        impactGenerator.impactOccurred()
    }
}
