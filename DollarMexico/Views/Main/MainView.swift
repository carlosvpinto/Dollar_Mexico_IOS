//
//  MainView.swift
//  DollarMexico
//
import SwiftUI

struct MainView: View {
    // ¡CAMBIO! Ahora es un @ObservedObject porque no es el dueño del ViewModel.
    @ObservedObject var viewModel: MainViewModel
    @FocusState private var isSearchFieldFocused: Bool
    

    
    var body: some View {
           ZStack {
               NavigationView {
                   VStack(spacing: 0) {
                       if !viewModel.isLoading || !viewModel.filteredRates.isEmpty {
                           headerView
                           List(viewModel.filteredRates) { rate in
                               NavigationLink(destination: CalculatorViewV2(rate: rate)) {
                                   MonitorRowView(rate: rate)
                               }
                               .listRowInsets(EdgeInsets()).listRowSeparator(.hidden).padding(.horizontal).padding(.vertical, 6).buttonStyle(.plain)
                           }
                           .listStyle(.plain).background(Color(.systemGroupedBackground))
                           .refreshable { await viewModel.refreshData() }
                       }
                   }
                   .background(Color(.systemGroupedBackground))
                   .navigationTitle("Dólar México")
                   .navigationBarTitleDisplayMode(.inline)
                   
                   // --- ¡NUEVO! AÑADIMOS EL ÍCONO A LA BARRA DE NAVEGACIÓN ---
                   .toolbar {
                       ToolbarItem(placement: .navigationBarTrailing) {
                           // El ícono solo aparece si `isConnected` en el ViewModel es `false`.
                           if !viewModel.isConnected {
                               Image(systemName: "wifi.slash")
                                   .foregroundColor(.red)
                                   .font(.headline)
                           }
                       }
                   }
                   
               }
               
               if viewModel.isLoading { LoadingView() }
               if let errorMessage = viewModel.errorMessage {
                   // (La vista de error no cambia)
                   VStack { Spacer(); Text(errorMessage).padding().frame(maxWidth: .infinity).background(Color.red.opacity(0.9)).foregroundColor(.white).cornerRadius(10).shadow(radius: 5).transition(.move(edge: .bottom).combined(with: .opacity)) }.padding().animation(.easeInOut, value: viewModel.errorMessage != nil)
               }
           }
       }
       
       private var headerView: some View {
           // (headerView no cambia)
           VStack(spacing: 16) { if let banxicoRate = viewModel.bancoDeMexicoRate { BancoDeMexicoCardView(rate: banxicoRate) }; HStack { TextField("Buscar Institución...", text: $viewModel.searchText).padding(8).padding(.leading, 24).background(Color(.secondarySystemBackground)).cornerRadius(8).overlay(Image(systemName: "magnifyingglass").foregroundColor(.gray).frame(maxWidth: .infinity, alignment: .leading).padding(.leading, 8)).focused($isSearchFieldFocused); if !viewModel.searchText.isEmpty { Button(action: { viewModel.searchText = "" }) { Image(systemName: "xmark.circle.fill").foregroundColor(.gray) }.padding(.trailing, 8).transition(.move(edge: .trailing).combined(with: .opacity)) } }.animation(.easeInOut(duration: 0.2), value: !viewModel.searchText.isEmpty) }.padding().background(Color(.secondarySystemBackground)).shadow(color: .black.opacity(0.1), radius: 5, y: 5)
       }
   }

   struct MainView_Previews: PreviewProvider {
       static var previews: some View {
           MainView(viewModel: MainViewModel(networkMonitor: NetworkMonitor()))
               .preferredColorScheme(.dark)
       }
   }
