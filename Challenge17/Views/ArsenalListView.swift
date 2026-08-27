//
//  ArsenalListView.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftUI
import SwiftData

struct ArsenalListView: View {
    @Environment(\.modelContext) private var modelContext
    
    // O SwiftData puxa automaticamente todos os arsenais salvos em ordem alfabética
    @Query(sort: \DrinkArsenal.name) private var arsenals: [DrinkArsenal]
    
    @State private var showingCreator = false
    
    var body: some View {
        NavigationStack {
            List {
                if arsenals.isEmpty {
                    ContentUnavailableView("Nenhum Arsenal",
                                           systemImage: "wineglass",
                                           description: Text("Clique no botão + para montar a sua primeira maleta de bebidas."))
                } else {
                    ForEach(arsenals) { arsenal in
                        // Na próxima fase vamos trocar este texto pela view 'iOSPartyView'
                        NavigationLink(destination: iOSPartyView(arsenal: arsenal)) {
                            VStack(alignment: .leading) {
                                Text(arsenal.name)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                // Mostra a listinha dos nomes das bebidas em baixo
                                let drinkNames = arsenal.drinks.map { $0.name }.joined(separator: ", ")
                                Text(drinkNames)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .onDelete(perform: deleteArsenal) // Swipe para deletar!
                }
            }
            .navigationTitle("Meus Arsenais")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingCreator = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreator) {
                ArsenalCreatorView()
            }
            .onAppear {
                WatchConnectivityManager.shared.sendArsenals(arsenals)
            }
            .onChange(of: arsenals) { oldValue, newValue in
                WatchConnectivityManager.shared.sendArsenals(newValue)
            }
        }
    }
    
    private func deleteArsenal(offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(arsenals[index])
        }
    }
}
