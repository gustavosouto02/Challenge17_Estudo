//
//  WatchPartyView.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftUI
import SwiftData
import WatchKit
import HealthKit

struct WatchPartyView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DrinkEvent.timestamp) private var eventHistory: [DrinkEvent]
    
    @Environment(WorkoutManager.self) private var workoutManager
    @Bindable var connectivityManager = WatchConnectivityManager.shared
    
    // Controla qual aba está ativa (começa no 1)
    @State private var selectedTab = 1
    @State private var isSessionEnded = false

    
    var userProfile: UserProfile {
        UserProfile(weightKg: HealthKitManager.shared.userWeightKg ?? 70.0,
                    biologicalSex: HealthKitManager.shared.biologicalSex ?? .notSet)
    }
    
    var totalCopos: Int { eventHistory.count }
    var totalVolumeML: Double { eventHistory.reduce(0) { $0 + $1.volumeConsumedML } }
    
    var body: some View {
        if isSessionEnded {
            // 🔹 Mostra o resumo
            PartySummaryView()
        } else {
            TabView(selection: $selectedTab) {
                
                // 🔹 ABA 1: Dashboard Principal (BAC e Métricas)
                dashboardTab
                    .tag(1)
                
                // 🔹 ABA 2: Adicionar Bebidas
                drinksTab
                    .tag(2)
                
                // 🔹 ABA 3: Controles
                controlsTab
                    .tag(3)
            }
            .tabViewStyle(.verticalPage) // Padrão nativo para exercícios no watchOS 10+
            .onAppear {
                if !workoutManager.isRunning {
                    workoutManager.startWorkout()
                }
            }
        }
    }
    
    // MARK: - Views das Abas
    
    private var dashboardTab: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { context in
            let currentBAC = BACCalculator.currentBAC(events: eventHistory, profile: userProfile, currentDate: context.date)
            
            VStack(spacing: 8) {
                // Métricas do Workout
                HStack(spacing: 12) {
                    if let startDate = workoutManager.session?.startDate {
                        VStack {
                            Text(startDate, style: .timer)
                                .font(.system(size: 14, weight: .semibold, design: .rounded).monospacedDigit())
                                .foregroundColor(.yellow)
                            Text("Festa").font(.system(size: 9)).foregroundColor(.secondary)
                        }
                    }
                    
                    VStack {
                        HStack(spacing: 2) {
                            Image(systemName: "heart.fill").foregroundColor(.red)
                            Text(String(format: "%.0f", workoutManager.heartRate))
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                        }
                        Text("BPM").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                    
                    VStack {
                        HStack(spacing: 2) {
                            Image(systemName: "flame.fill").foregroundColor(.orange)
                            Text(String(format: "%.0f", workoutManager.activeEnergy))
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                        }
                        Text("Kcal").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                }
                
                Divider()
                
                // Cálculo do BAC Atual
                VStack(spacing: 0) {
                    Text(String(format: "%.3f g/L", currentBAC))
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundColor(bacColor(for: currentBAC))
                    
                    Text("Alcoolemia (BAC)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Resumo
                HStack {
                    VStack {
                        Text("\(totalCopos)").font(.headline)
                        Text("Copos").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                    Spacer()
                    VStack {
                        Text(String(format: "%.0f ml", totalVolumeML)).font(.headline)
                        Text("Ingeridos").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.top, 8)
        }
    }
    
    private var drinksTab: some View {
        VStack {
            Text("Registrar Consumo")
                .font(.caption)
                .bold()
                .padding(.bottom, 4)
            
            if connectivityManager.selectedDrinks.isEmpty {
                Text("Aguardando iPhone...")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                    ForEach(connectivityManager.selectedDrinks) { drink in
                        Button(action: {
                            registerDrink(drink)
                            // 🔹 Mágica de UX: Volta automaticamente pro Dashboard após bater no drink!
                            withAnimation { selectedTab = 1 }
                        }) {
                            VStack(spacing: 4) {
                                Image(systemName: drink.iconName).font(.title3)
                                Text(drink.name).font(.system(size: 11, weight: .bold)).lineLimit(1)
                                Text("\(String(format: "%.0f", drink.defaultVolumeML))ml").font(.system(size: 9)).foregroundColor(.secondary)
                            }
                            .frame(height: 55)
                            .frame(maxWidth: .infinity)
                        }
                        .tint(.indigo)
                    }
                }
            }
        }
    }
    
        private var controlsTab: some View {
        VStack {
            Button(action: {
                workoutManager.endWorkout()
                // 🔹 Diz para a interface que a festa acabou
                isSessionEnded = true
            }) {
                HStack {
                    Image(systemName: "xmark")
                    Text("Encerrar Festa")
                }
                .font(.headline)
                .foregroundColor(.red)
            }
            .tint(.red.opacity(0.2))
        }
    }

    
    // MARK: - Funções de Apoio
    
    private func registerDrink(_ drink: DrinkModel) {
        let calories = drink.defaultVolumeML * drink.kcalPerML
        let pureAlcohol = drink.defaultVolumeML * drink.pureAlcoholPerML
        
        let newEvent = DrinkEvent(
            drinkName: drink.name,
            volumeConsumedML: drink.defaultVolumeML,
            pureAlcoholML: pureAlcohol,
            calories: calories
        )
        modelContext.insert(newEvent)
        WKInterfaceDevice.current().play(.success)
    }
    
    private func bacColor(for bac: Double) -> Color {
        if bac == 0 { return .gray }
        if bac < 0.2 { return .green }
        if bac < 0.6 { return .yellow }
        if bac < 1.0 { return .orange }
        return .red
    }
}
