//
//  HealthKitManager.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import Foundation
import HealthKit
import Observation

@Observable
final class HealthKitManager {
    static let shared = HealthKitManager()
    let healthStore = HKHealthStore()
    
    var isAuthorized = false
    var userWeightKg: Double?
    var biologicalSex: HKBiologicalSex?
    
    private init() {}
    
    /// Solicita as permissões do usuário
    func requestAuthorization() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw NSError(domain: "HealthKitManager", code: 1, userInfo: [NSLocalizedDescriptionKey: "HealthKit não está disponível neste dispositivo."])
        }
        
        // Dados que vamos Ler
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.characteristicType(forIdentifier: .biologicalSex)!,
            HKObjectType.quantityType(forIdentifier: .bodyMass)!,
            HKObjectType.quantityType(forIdentifier: .height)!,
        ]
        
        // Dados que vamos Escrever
        let typesToShare: Set<HKSampleType> = [
            HKObjectType.workoutType(),
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        ]
        
        try await healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead)
        self.isAuthorized = true
    }
    
    /// Lê as características essenciais para o cálculo do BAC
    func fetchUserCharacteristics() async throws {
        // Obter Sexo Biológico (Sync)
        if let sexCharacteristic = try? healthStore.biologicalSex() {
            self.biologicalSex = sexCharacteristic.biologicalSex
        }
        
        // Obter Peso (Async - requer query no banco de dados do Health)
        let weightType = HKQuantityType.quantityType(forIdentifier: .bodyMass)!
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        self.userWeightKg = try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(sampleType: weightType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { _, results, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let sample = results?.first as? HKQuantitySample else {
                    // Sem peso registrado
                    continuation.resume(returning: nil)
                    return
                }
                
                let weight = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .kilo))
                continuation.resume(returning: weight)
            }
            healthStore.execute(query)
        }
    }
}
