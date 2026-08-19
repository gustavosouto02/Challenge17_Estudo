//
//  iOSPartyView.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftUI
import SwiftData
import HealthKit

struct iOSPartyView: View {
    // Recebemos o arsenal selecionado na tela anterior
    @Bindable var arsenal: DrinkArsenal
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \DrinkEvent.timestamp) private var eventHistory: [DrinkEvent]
    
    // O motor do Pedômetro exclusivo do iPhone
    var phoneWorkout = PhoneWorkoutManager.shared
    
    // Controle de qual slot de bebida (0 a 3) o usuário quer trocar ao segurar o botão
    @State private var slotToReplace: Int? = nil
    
    var userProfile: UserProfile {
        UserProfile(weightKg: HealthKitManager.shared.userWeightKg ?? 70.0,
                    biologicalSex: HealthKitManager.shared.biologicalSex ?? .notSet)
    }
    
    var totalCopos: Int { eventHistory.count }
    var totalVolumeML: Double { eventHistory.reduce(0) { $0 + $1.volumeConsumedML } }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // MARK: - 1. HEADER (BAC e Métricas do iPhone)
                TimelineView(.periodic(from: .now, by: 1.0)) { context in
                    let currentBAC = BACCalculator.currentBAC(events: eventHistory, profile: userProfile, currentDate: context.date)
                    
                    VStack(spacing: 16) {
                        HStack(spacing: 24) {
                            if let start = phoneWorkout.startDate {
                                VStack {
                                    Text(start, style: .timer)
                                        .font(.title3.monospacedDigit().bold())
                                        .foregroundColor(.yellow)
                                    Text("Duração").font(.caption2).foregroundColor(.secondary)
                                }
                            }
                            
                            VStack {
                                HStack(spacing: 2) {
                                    Image(systemName: "shoeprints.fill").foregroundColor(.blue)
                                    Text("\(phoneWorkout.steps)").font(.title3.bold())
                                }
                                Text("Passos").font(.caption2).foregroundColor(.secondary)
                            }
                            
                            VStack {
                                HStack(spacing: 2) {
                                    Image(systemName: "flame.fill").foregroundColor(.orange)
                                    Text(String(format: "%.0f", phoneWorkout.activeCalories)).font(.title3.bold())
                                }
                                Text("Kcal Ativas").font(.caption2).foregroundColor(.secondary)
                            }
                        }
                        
                        Divider()
                        
                        VStack(spacing: 0) {
                            Text(String(format: "%.3f g/L", currentBAC))
                                .font(.system(size: 46, weight: .black, design: .rounded))
                                .foregroundColor(bacColor(for: currentBAC))
                            Text("Alcoolemia (BAC)").font(.subheadline).foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(16)
                
                // MARK: - 2. RESUMO DE CONSUMO
                HStack {
                    VStack {
                        Text("\(totalCopos)").font(.title.bold())
                        Text("Copos Ingeridos").font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    VStack {
                        Text(String(format: "%.0f ml", totalVolumeML)).font(.title.bold())
                        Text("Volume Total").font(.caption).foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 30)
                
                Divider()
                
                // MARK: - 3. ARSENAL (Substituição ao Vivo)
                VStack(alignment: .leading) {
                    Text("Bebidas (Segure para substituir)")
                        .font(.caption)
                        .bold()
                        .foregroundColor(.secondary)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        // Iteramos pelos índices (0 até 3)
                        ForEach(0..<arsenal.drinks.count, id: \.self) { index in
                            let drink = arsenal.drinks[index]
                            
                            Button(action: {
                                registerDrink(drink)
                            }) {
                                VStack(spacing: 8) {
                                    Image(systemName: drink.iconName).font(.title)
                                    Text(drink.name).font(.subheadline.bold()).lineLimit(1)
                                    Text("\(String(format: "%.0f", drink.defaultVolumeML))ml")
                                        .font(.caption2).foregroundColor(.secondary)
                                }
                                .frame(height: 90)
                                .frame(maxWidth: .infinity)
                                .background(Color(UIColor.tertiarySystemFill))
                                .cornerRadius(16)
                            }
                            .buttonStyle(.plain)
                            // 🔹 Mágica: Toque Longo aciona a troca!
                            .simultaneousGesture(LongPressGesture().onEnded { _ in
                                // Dá uma leve tremida de Feedback no celular
                                let impactMed = UIImpactFeedbackGenerator(style: .medium)
                                impactMed.impactOccurred()
                                slotToReplace = index
                            })
                        }
                    }
                }
                
                Button(action: {
                    phoneWorkout.endWorkout()
                    WatchConnectivityManager.shared.sendEndPartyCommand() // Avisa o relógio
                    dismiss() // Volta pra lista de arsenais do celular
                }) {
                    Text("Encerrar Festa")
                        .font(.headline)
                        .foregroundColor(.red)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(16)
                }

            }
            .padding()
        }
        .navigationTitle(arsenal.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !phoneWorkout.isRunning {
                try? modelContext.delete(model: DrinkEvent.self)
                phoneWorkout.startWorkout()
            }
            // Manda o relógio iniciar a mesma festa em sincronia!
            WatchConnectivityManager.shared.sendStartPartyCommand(with: arsenal.drinks)
        }
        .onChange(of: WatchConnectivityManager.shared.lastReceivedDrinkEvent) { _, newEvent in
            if let event = newEvent {
                // MÁGICA: Pega o gole que chegou pelo ar e salva no banco local!
                modelContext.insert(event)
            }
        }
        .onChange(of: WatchConnectivityManager.shared.shouldEndParty) { _, end in
            if end {
                phoneWorkout.endWorkout()
                WatchConnectivityManager.shared.shouldEndParty = false // Reseta o status
                dismiss() // Fecha a tela do celular sozinho!
            }
        }

        // Abre o Sheet de pesquisa se algum slot foi clicado longamente
        .sheet(item: slotToReplaceWrapper) { wrapper in            DrinkReplacementSheet(
                onReplaced: { newDrink in
                    // 1. Atualiza a bebida no array do SwiftData
                    arsenal.drinks[wrapper.index] = newDrink
                    // 2. Manda o Arsenal atualizado pro Watch redesenhar a tela dele!
                    WatchConnectivityManager.shared.sendStartPartyCommand(with: arsenal.drinks)
                }
            )
        }
    }
    
    // Wrapper simples para o SwiftUI conseguir abrir um Sheet passando um Int (Index)
    private var slotToReplaceWrapper: Binding<SlotWrapper?> {
        Binding(
            get: { slotToReplace != nil ? SlotWrapper(index: slotToReplace!) : nil },
            set: { slotToReplace = $0?.index }
        )
    }
    
    struct SlotWrapper: Identifiable {
        let id = UUID()
        let index: Int
    }
    
    // MARK: - Funções de Apoio
    
    private func registerDrink(_ drink: DrinkModel) {
        let calories = drink.defaultVolumeML * drink.kcalPerML
        let pureAlcohol = drink.defaultVolumeML * drink.pureAlcoholPerML
        let newEvent = DrinkEvent(drinkName: drink.name, volumeConsumedML: drink.defaultVolumeML, pureAlcoholML: pureAlcohol, calories: calories)
        
        // Salva localmente no iPhone
        modelContext.insert(newEvent)
        
        // Dispara o Bluetooth para o Watch salvar a mesma coisa!
        WatchConnectivityManager.shared.sendDrinkEvent(newEvent)
        
        let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
        impactHeavy.impactOccurred()
    }
    
    private func bacColor(for bac: Double) -> Color {
        if bac == 0 { return .gray }
        if bac < 0.2 { return .green }
        if bac < 0.6 { return .yellow }
        if bac < 1.0 { return .orange }
        return .red
    }
}

struct DrinkReplacementSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    // Closure que devolve a bebida escolhida pra quem chamou
    var onReplaced: (DrinkModel) -> Void
    
    @State private var searchText = ""
    
    var filteredDrinks: [DrinkModel] {
        if searchText.isEmpty { return DrinkCatalog.allDrinks }
        return DrinkCatalog.allDrinks.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        NavigationStack {
            List(filteredDrinks) { drink in
                Button(action: {
                    onReplaced(drink)
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: drink.iconName).foregroundColor(.indigo)
                        VStack(alignment: .leading) {
                            Text(drink.name).font(.headline).foregroundColor(.primary)
                            Text(drink.category.rawValue).font(.caption).foregroundColor(.secondary)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Buscar nova bebida...")
            .navigationTitle("Substituir Bebida")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
}
