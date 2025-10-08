//
//  NotificationsTabView.swift
//  DollarMexico
//
//  Created by Carlos Vicente Pinto on 9/14/25.
//
//
//  NotificationsTabView.swift
//  DollarMexico
//
import SwiftUI

struct NotificationsTabView: View {
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "bell")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                Text("Notificaciones")
                    .font(.largeTitle)
                Text("Aquí podrás configurar alertas de precios.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .navigationTitle("Notificaciones")
        }
    }
}
