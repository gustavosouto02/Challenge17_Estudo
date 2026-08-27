//
//  WatchPartyView.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftUI
import SwiftData
import SwiftData
import WatchKit
import HealthKit
import WidgetKit


struct WatchPartyView: View {
    // Recebemos o arsenal (seja da lista do próprio relógio, ou do WCSession vindo do iPhone)
    @Bindable var arsenal: DrinkArsenal
    
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DrinkEvent.timestamp) private var eventHistory: [DrinkEvent]
    @Environment(WorkoutManager.self) private var workoutManager
    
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
            PartySummaryView()
        } else {
            TabView(selection: $selectedTab) {
                dashboardTab.tag(1)
                drinksTab.tag(2)
                controlsTab.tag(3)
            }
            .tabViewStyle(.verticalPage)
            .onAppear {
                if !workoutManager.isRunning {
                    try? modelContext.delete(model: DrinkEvent.self)
                    workoutManager.startWorkout() }
                // 🔹 Se o usuário der Start pelo Relógio, nós mandamos o iPhone ligar a festa de lá!
                WatchConnectivityManager.shared.sendStartPartyCommand(with: arsenal.drinks)
            }
            // 🔹 Se o usuário editar a bebida no iPhone, a rede atualiza essa variável:
            .onChange(of: WatchConnectivityManager.shared.remoteDrinksStart) { _, newDrinks in
                if !newDrinks.isEmpty {
                    // Nós injetamos as novas bebidas no Arsenal do relógio, e a UI muda na hora!
                    arsenal.drinks = newDrinks
                    WKInterfaceDevice.current().play(.click) // Vibra para avisar que a bebida mudou!
                }
            }
            .onChange(of: WatchConnectivityManager.shared.lastReceivedDrinkEvent) { _, newEvent in
                if let event = newEvent {
                    // MÁGICA: Pega o gole que chegou pelo ar e salva no banco local!
                    modelContext.insert(event)
                    updateWidgetBAC(with: event)
                }
            }
            .onChange(of: WatchConnectivityManager.shared.shouldEndParty) { _, end in
                if end {
                    workoutManager.endWorkout()
                    isSessionEnded = true // Joga o relógio pra tela do BAC Máximo
                }
            }
            .onOpenURL { url in
                if url.absoluteString == "challenge17://addDrink" {
                    selectedTab = 2
                }
            }
        }
    }
    
    // MARK: - Views das Abas
    
    private var dashboardTab: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { context in
            let currentBAC = BACCalculator.currentBAC(events: eventHistory, profile: userProfile, currentDate: context.date)
            
            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    if let startDate = workoutManager.sessionStartDate {
                        VStack {
                            Text(startDate, style: .timer).font(.system(size: 14, weight: .semibold, design: .rounded).monospacedDigit()).foregroundColor(.yellow)
                            Text("Festa").font(.system(size: 9)).foregroundColor(.secondary)
                        }
                    }
                    VStack {
                        HStack(spacing: 2) {
                            Image(systemName: "heart.fill").foregroundColor(.red)
                            Text(String(format: "%.0f", workoutManager.heartRate)).font(.system(size: 14, weight: .bold, design: .rounded))
                        }
                        Text("BPM").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                    VStack {
                        HStack(spacing: 2) {
                            Image(systemName: "flame.fill").foregroundColor(.orange)
                            Text(String(format: "%.0f", workoutManager.activeEnergy)).font(.system(size: 14, weight: .bold, design: .rounded))
                        }
                        Text("Kcal").font(.system(size: 9)).foregroundColor(.secondary)
                    }
                }
                
                Divider()
                
                VStack(spacing: 0) {
                    Text(String(format: "%.3f g/L", currentBAC))
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundColor(bacColor(for: currentBAC))
                    Text("Alcoolemia (BAC)").font(.caption2).foregroundColor(.secondary)
                }
                
                Spacer()
                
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
            Text("Registrar Consumo").font(.caption).bold().padding(.bottom, 4)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                // 🔹 Agora iteramos diretamente sobre o array de drinks do arsenal!
                ForEach(arsenal.drinks) { drink in
                    Button(action: {
                        registerDrink(drink)
                        withAnimation { selectedTab = 1 }
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: drink.iconName).font(.title3)
                            Text(drink.name).font(.system(size: 11, weight: .bold)).lineLimit(1)
                            Text("\(String(format: "%.0f", drink.defaultVolumeML))ml").font(.system(size: 9)).foregroundColor(.secondary)
                        }
                        .frame(height: 55).frame(maxWidth: .infinity)
                    }
                    .tint(.indigo)
                }
            }
        }
    }
    
    private var controlsTab: some View {
        VStack {
            Button(action: {
                workoutManager.endWorkout()
                isSessionEnded = true
            }) {
                HStack {
                    Image(systemName: "xmark")
                    Text("Encerrar Festa")
                }
                .font(.headline).foregroundColor(.red)
            }
            .tint(.red.opacity(0.2))
        }
    }
    
    private func registerDrink(_ drink: DrinkModel) {
        let calories = drink.defaultVolumeML * drink.kcalPerML
        let pureAlcohol = drink.defaultVolumeML * drink.pureAlcoholPerML
        let newEvent = DrinkEvent(drinkName: drink.name, volumeConsumedML: drink.defaultVolumeML, pureAlcoholML: pureAlcohol, calories: calories)
        
        modelContext.insert(newEvent)
        WKInterfaceDevice.current().play(.success)
        
        // Atualiza a Widget repassando o evento recém-criado
        updateWidgetBAC(with: newEvent)
        
        // 🔹 Dispara pro iPhone o gole que você acabou de dar no Watch!
        WatchConnectivityManager.shared.sendDrinkEvent(newEvent)
    }
    
    private func updateWidgetBAC(with newEvent: DrinkEvent? = nil) {
        var allEvents = eventHistory
        if let newEvent = newEvent {
            allEvents.append(newEvent)
        }
        let currentBAC = BACCalculator.currentBAC(events: allEvents, profile: userProfile, currentDate: Date())
        
        // Salva o BAC. Tentamos no App Group, mas também no standard (caso o Widget esteja embutido no target principal)
        if let groupDefaults = UserDefaults(suiteName: "group.challenge17") {
            groupDefaults.set(currentBAC, forKey: "currentBAC")
        }
        UserDefaults.standard.set(currentBAC, forKey: "currentBAC")
        
        // Força a complication a se redesenhar com o novo valor
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    private func bacColor(for bac: Double) -> Color {
        if bac == 0 { return .gray }
        if bac < 0.2 { return .green }
        if bac < 0.6 { return .yellow }
        if bac < 1.0 { return .orange }
        return .red
    }
}
