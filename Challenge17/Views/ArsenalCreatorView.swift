//
//  ArsenalCreatorView.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftUI
import SwiftData

struct ArsenalCreatorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var arsenalName = ""
    @State private var selectedDrinks: Set<DrinkModel> = []
    
    // Puxa o catálogo que criamos na versão 1
    let catalog = DrinkCatalog.allDrinks
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Nome do Arsenal") {
                    TextField("Ex: Esquenta Eletrônico", text: $arsenalName)
                }
                
                Section(header: Text("Selecione 4 bebidas"), footer: Text("\(selectedDrinks.count)/4 selecionadas")) {
                    ForEach(catalog) { drink in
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
                                    .font(.title3)
                            }
                        }
                        .contentShape(Rectangle()) // Deixa a linha toda clicável
                        .onTapGesture {
                            if selectedDrinks.contains(drink) {
                                selectedDrinks.remove(drink)
                            } else if selectedDrinks.count < 4 {
                                selectedDrinks.insert(drink)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Novo Arsenal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        saveArsenal()
                    }
                    // Só deixa salvar se tiver nome E exatamente 4 bebidas
                    .disabled(arsenalName.isEmpty || selectedDrinks.count != 4)
                }
            }
        }
    }
    
    private func saveArsenal() {
        // Converte o Set de volta para Array e salva no SwiftData
        let newArsenal = DrinkArsenal(name: arsenalName, drinks: Array(selectedDrinks))
        modelContext.insert(newArsenal)
        dismiss()
    }
}
