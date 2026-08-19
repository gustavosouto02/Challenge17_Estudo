//
//  WorkoutManager.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import HealthKit
import Observation

@Observable
final class WorkoutManager: NSObject, HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    
    var session: HKWorkoutSession?
    var builder: HKLiveWorkoutBuilder?
    
    // daddos da tela
    var heartRate: Double = 0
    var activeEnergy: Double = 0
    var sessionStartDate: Date?

    
    var isRunning = false
    
    // Inicia a sessão de HealthKit.
    // O tipo .dance é ideal pois conta o batimento e calorias focado no movimento do braço/corpo solto.
    func startWorkout() {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .cardioDance
        configuration.locationType = .indoor
        
        let healthStore = HealthKitManager.shared.healthStore
        
        do {
            session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            builder = session?.associatedWorkoutBuilder()
        } catch {
            print("❌ Erro ao criar sessão de treino: \(error)")
            return
        }
        
         builder?.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
        
        session?.delegate = self
        builder?.delegate = self
        
        let startDate = Date()
        
        self.isRunning = true
        self.sessionStartDate = startDate
        
        session?.startActivity(with: startDate)
        builder?.beginCollection(withStart: startDate){ success, error in
            if success {
                print("Festa Iniciada no HealthKit!")
            }
        }
    }
    
    // Finaliza a sessão e salva o exercício no app Fitness (Atividade)
    func endWorkout() {
        session?.end()
        builder?.endCollection(withEnd: Date()) { success, error in
            self.builder?.finishWorkout { workout, error in
                Task { @MainActor in
                    self.isRunning = false
                    self.sessionStartDate = nil 
                    print("Festa Finalizada!")
                }
            }
        }
    }
    
    // HKWorkoutSessionDelegate
    
    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        if toState == .ended {
            Task { @MainActor in
                self.isRunning = false
            }
        }
    }
    
    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("⚠️ Sessão falhou: \(error.localizedDescription)")
    }
    
     // HKLiveWorkoutBuilderDelegate
    
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType else { continue }
            let statistics = workoutBuilder.statistics(for: quantityType)
            
            DispatchQueue.main.async {
                switch quantityType.identifier {
                case HKQuantityTypeIdentifier.activeEnergyBurned.rawValue:
                    let energyUnit = HKUnit.kilocalorie()
                    let value = statistics?.sumQuantity()?.doubleValue(for: energyUnit)
                    self.activeEnergy = value ?? 0
                    
                case HKQuantityTypeIdentifier.heartRate.rawValue:
                    let heartRateUnit = HKUnit.count().unitDivided(by: HKUnit.minute())
                    let value = statistics?.mostRecentQuantity()?.doubleValue(for: heartRateUnit)
                    self.heartRate = value ?? 0
                    
                default:
                    break
                }
            }
        }
    }
    
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // Eventos como Pause/Resume
    }
    
}
