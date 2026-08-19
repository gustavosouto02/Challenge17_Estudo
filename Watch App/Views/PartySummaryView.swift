//
//  PartySummaryView.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftUI
import SwiftData
import WatchKit
import HealthKit

struct PartySummaryView: View {
    // Pegamos o histórico pra fazer os cálculos finais
    @Query(sort: \DrinkEvent.timestamp) private var eventHistory: [DrinkEvent]
    @Environment(WorkoutManager.self) private var workoutManager
    @Environment(\.dismiss) private var dismiss

    
    // O Environment do banco nos permite "limpar" os dados para a próxima festa
    @Environment(\.modelContext) private var modelContext
    
    var userProfile: UserProfile {
        UserProfile(weightKg: HealthKitManager.shared.userWeightKg ?? 70.0,
                    biologicalSex: HealthKitManager.shared.biologicalSex ?? .notSet)
    }
    
    // MARK: - Cálculos Finais
    
    // O BAC Máximo é calculado pegando o total de álcool e dividindo pelo fator corporal (ignorando a degradação temporal)
    var maxBAC: Double {
        let r = userProfile.widmarkRFactor
        let weight = userProfile.weightKg
        guard weight > 0 else { return 0 }
        let totalAlcoholGrams = eventHistory.reduce(0) { $0 + $1.pureAlcoholGrams }
        return totalAlcoholGrams / (weight * r)
    }
    
    var caloriasIngeridas: Double {
        eventHistory.reduce(0) { $0 + $1.calories }
    }
    
    var caloriasQueimadas: Double {
        workoutManager.activeEnergy
    }
    
    var saldoCalorico: Double {
        caloriasQueimadas - caloriasIngeridas
    }
    
    // Usa o BACCalculator para descobrir quantos segundos faltam
    var timeToSoberSeconds: TimeInterval {
        let currentBAC = BACCalculator.currentBAC(events: eventHistory, profile: userProfile)
        return BACCalculator.timeToSober(currentBAC: currentBAC)
    }
    
    // Transforma os segundos em uma Data Futura para usar no Timer do SwiftUI
    var soberDate: Date {
        Date().addingTimeInterval(timeToSoberSeconds)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Título
                Text("Fim de Festa! 🪩")
                    .font(.headline)
                    .foregroundColor(.indigo)
                
                // CARD 1: BAC MÁXIMO
                VStack {
                    Text("Pico de Alcoolemia")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(String(format: "%.3f g/L", maxBAC))
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(.red)
                }
                
                // CARD 2: TEMPO ATÉ SOBRIEDADE
                if timeToSoberSeconds > 0 {
                    VStack {
                        Text("100% Sóbrio em:")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        // O SwiftUI cuida de fazer a contagem regressiva visualmente até chegar na 'soberDate'
                        Text(soberDate, style: .timer)
                            .font(.system(size: 20, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundColor(.green)
                    }
                } else {
                    Text("Você já está sóbrio! 💧")
                        .font(.footnote)
                        .bold()
                        .foregroundColor(.green)
                }
                
                Divider().padding(.horizontal)
                
                // CARD 3: SALDO CALÓRICO
                HStack(spacing: 20) {
                    VStack {
                        Image(systemName: "flame.fill").foregroundColor(.orange)
                        Text(String(format: "%.0f", caloriasQueimadas))
                            .font(.headline)
                        Text("Queimou").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                    VStack {
                        Image(systemName: "takeoutbox.fill").foregroundColor(.purple)
                        Text(String(format: "%.0f", caloriasIngeridas))
                            .font(.headline)
                        Text("Ingeriu").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                }
                
                Text(saldoCalorico >= 0 ? "Você queimou mais do que bebeu! 🔥" : "Você bebeu mais do que queimou! 🍔")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(saldoCalorico >= 0 ? .green : .red)
                    .multilineTextAlignment(.center)
                
                // BOTÃO FINAL
                Button(action: {
                    try? modelContext.delete(model: DrinkEvent.self)
                    
                    // Avisa o iPhone para fechar também
                    WatchConnectivityManager.shared.sendEndPartyCommand()
                    
                    // Fecha graciosamente as janelas e volta pra lista de arsenais no relógio
                    WatchConnectivityManager.shared.isRemotePartyStarted = false
                    WatchConnectivityManager.shared.shouldEndParty = false
                    dismiss()
                }) {
                    Text("Finalizar e Fechar")
                        .bold()

                }
                .tint(.indigo)
                .padding(.top, 8)
            }
            .padding(.horizontal, 4)
        }
    }
}
