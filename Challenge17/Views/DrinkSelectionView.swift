//
//  DrinkSelectionView.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftUI

struct DrinkSelectionView: View {
    @State private var searchText = ""
    @State private var selectedDrinks: Set<DrinkModel> = []
    
    // Computed property para filtrar a busca
    var filteredDrinks: [DrinkModel] {
        if searchText.isEmpty {
            return DrinkCatalog.allDrinks
        } else {
            return DrinkCatalog.allDrinks.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationStack {
            List(filteredDrinks) { drink in
                HStack {
                    Image(systemName: drink.iconName)
                        .foregroundColor(.indigo)
                        .frame(width: 30)
                    
                    VStack(alignment: .leading) {
                        Text(drink.name).font(.headline)
                        Text(drink.category.rawValue).font(.subheadline).foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if selectedDrinks.contains(drink) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                    }
                }
                .contentShape(Rectangle()) // Deixa a linha inteira clicável
                .onTapGesture {
                    if selectedDrinks.contains(drink) {
                        selectedDrinks.remove(drink)
                    } else if selectedDrinks.count < 4 {
                        selectedDrinks.insert(drink)
                    }
                }
            }
            .navigationTitle("Escolha 4 Bebidas")
            .searchable(text: $searchText, prompt: "Buscar cerveja, destilado...")
            .toolbar {
                ToolbarItem(placement: .bottomBar) {
                    Button(action: {
                        startParty()
                    }) {
                        Text(selectedDrinks.count == 4 ? "Iniciar Festa! 🎉" : "Selecione \(selectedDrinks.count)/4")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(selectedDrinks.count == 4 ? .indigo : .gray)
                    .disabled(selectedDrinks.count != 4)
                }
            }
        }
        .onAppear {
            // Assim que o app abre, pede as permissões do HealthKit e pega peso/sexo
            Task {
                try? await HealthKitManager.shared.requestAuthorization()
                try? await HealthKitManager.shared.fetchUserCharacteristics()
            }
        }
    }
    
    private func startParty() {
        // Envia as bebidas para o Apple Watch
        let drinksArray = Array(selectedDrinks)
        WatchConnectivityManager.shared.sendStartPartyCommand(with: drinksArray)
        
        print("Bebidas enviadas para o Watch!")
        // TODO: Mostrar um Alert ou mudar o estado para a tela de "Festa Ativa"
    }
}
