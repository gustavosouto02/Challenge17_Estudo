//
//  PhoneWorkoutManager.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import CoreMotion
import Observation

@Observable
final class PhoneWorkoutManager {
    static let shared = PhoneWorkoutManager()
    
    private let pedometer = CMPedometer()
    
    // Métricas ao vivo para a tela do iPhone
    var steps: Int = 0
    var distanceMeters: Double = 0
    var activeCalories: Double = 0
    
    var isRunning = false
    var startDate: Date?
    
    private init() {}
    
    /// Inicia o monitoramento de passos pelo sensor de movimento do iPhone
    func startWorkout() {
        self.startDate = Date()
        self.isRunning = true
        
        guard CMPedometer.isStepCountingAvailable() else {
            print("⚠️ Pedômetro não está disponível neste dispositivo (Simuladores não possuem pedômetro).")
            return
        }
        
        pedometer.startUpdates(from: Date()) { [weak self] data, error in
            guard let self = self, let data = data, error == nil else {
                print("❌ Erro ao ler pedômetro: \(String(describing: error))")
                return
            }
            
            DispatchQueue.main.async {
                self.steps = data.numberOfSteps.intValue
                self.distanceMeters = data.distance?.doubleValue ?? 0.0
                
                // Fórmula genérica de calorias baseada em passos para o MVP.
                // Na média, 1 passo = ~0.04 a 0.05 Kcal de queima ativa.
                self.activeCalories = Double(self.steps) * 0.045
            }
        }
    }
    
    /// Encerra o monitoramento
    func endWorkout() {
        pedometer.stopUpdates()
        self.startDate = nil
        self.isRunning = false
        
        // TODO na Fase Final: Poderíamos pegar o total acumulado aqui e salvar
        // de uma vez só no HealthKit do usuário como um "Treino de Dança".
    }
}
