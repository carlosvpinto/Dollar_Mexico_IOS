//
//  NetworkMonitor.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 8/27/25.
//
import Foundation
import Network

// Un objeto observable que monitorea el estado de la red.
class NetworkMonitor: ObservableObject {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    @Published var isConnected: Bool = true
    
    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
            }
        }
        monitor.start(queue: queue)
    }
}
