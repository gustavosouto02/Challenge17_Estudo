//
//  WatchArsenalListView.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftUI
import SwiftData

struct WatchArsenalListView: View {
    @Environment(\.modelContext) private var modelContext
    // O SwiftData se encarrega de sincronizar os arsenais do iPhone pra cá (via iCloud, ou WCSession caso falte CloudKit)
    @Query(sort: \DrinkArsenal.name) private var arsenals: [DrinkArsenal]
    
    // Escuta se o iPhone mandou um comando de Start Party
    @Bindable var connectivity = WatchConnectivityManager.shared
    
    var body: some View {
        NavigationStack {
            if arsenals.isEmpty {
                Text("Crie Arsenais no seu iPhone primeiro!")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .padding()
            } else {
                List(arsenals) { arsenal in
                    NavigationLink(destination: WatchPartyView(arsenal: arsenal)) {
                        VStack(alignment: .leading) {
                            Text(arsenal.name)
                                .font(.headline)
                            Text("\(arsenal.drinks.count) bebidas")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .navigationTitle("Arsenais")
            }
        }
        // 🔹 Se o iPhone iniciar a festa primeiro, forçamos o relógio a entrar na tela de festa usando o Arsenal provido pelo WCSession
        .sheet(isPresented: $connectivity.isRemotePartyStarted) {
            // Cria um Arsenal temporário só pro relógio espelhar o iPhone
            let remoteArsenal = DrinkArsenal(name: "Festa do iPhone", drinks: connectivity.remoteDrinksStart)
            WatchPartyView(arsenal: remoteArsenal)
        }
        .onChange(of: connectivity.receivedArsenals) { oldValue, newArsenals in
            guard let newArsenals = newArsenals else { return }
            syncArsenals(newArsenals)
        }
    }
    
    private func syncArsenals(_ received: [TransferableArsenal]) {
        // Remove os antigos e adiciona os novos que chegaram do iPhone
        for arsenal in arsenals {
            modelContext.delete(arsenal)
        }
        for tArsenal in received {
            let newArsenal = DrinkArsenal(id: tArsenal.id, name: tArsenal.name, drinks: tArsenal.drinks)
            modelContext.insert(newArsenal)
        }
    }
}
