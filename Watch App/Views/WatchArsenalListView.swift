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
    // O SwiftData se encarrega de sincronizar os arsenais do iPhone pra cá (via iCloud)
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
    }
}
