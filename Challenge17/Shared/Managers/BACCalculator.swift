//
//  BACCalculator.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import Foundation

struct BACCalculator {
    
    /// Calcula a Alcoolemia (BAC) em tempo real (g/L ou ‰) baseada na lista de eventos e perfil do usuário.
    static func currentBAC(events: [DrinkEvent], profile: UserProfile, currentDate: Date = .now) -> Double {
        guard !events.isEmpty, profile.weightKg > 0 else { return 0.0 }
        
        let totalAlcoholGrams = events.reduce(0) { $0 + $1.pureAlcoholGrams }
        
        // Calculamos a degradação desde o horário do PRIMEIRO drink ingerido.
        // Taxa média de eliminação metabólica: 0.15 g/L por hora.
        guard let firstEventTime = events.min(by: { $0.timestamp < $1.timestamp })?.timestamp else { return 0.0 }
        
        let hoursPassed = currentDate.timeIntervalSince(firstEventTime) / 3600.0
        let metabolicDecay = max(0, 0.15 * hoursPassed)
        
        // Fórmula de Widmark: BAC = (Álcool em gramas / (Peso Kg * r)) - Eliminação metabólica
        let bac = (totalAlcoholGrams / (profile.weightKg * profile.widmarkRFactor)) - metabolicDecay
        
        return max(0.0, bac) // O BAC não pode ser negativo
    }
    
    /// Estima em segundos o tempo restante para a sobriedade total (BAC = 0)
    static func timeToSober(currentBAC: Double) -> TimeInterval {
        guard currentBAC > 0 else { return 0 }
        let hoursToSober = currentBAC / 0.15 // Taxa fixa de 0.15 g/h de eliminação
        return hoursToSober * 3600.0 // Retornamos em segundos
    }
}
