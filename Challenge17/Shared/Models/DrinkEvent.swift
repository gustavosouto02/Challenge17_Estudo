//
//  DrinkEvent.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import Foundation
import SwiftData

@Model
final class DrinkEvent{
    var id: UUID
    var timestamp: Date
    var drinkName: String
    var volumeConsumedML: Double
    var pureAlcoholML: Double
    var calories: Double
    
    // Computed property para obter álcool em gramas (Crucial para a fórmula de Widmark)
    // A densidade do etanol é ~0.789 g/mL
    @Transient var pureAlcoholGrams: Double {
        return pureAlcoholML * 0.789
    }
    
    init(id: UUID = UUID(), timestamp: Date = Date(), drinkName: String, volumeConsumedML: Double, pureAlcoholML: Double, calories: Double) {
        self.id = id
        self.timestamp = timestamp
        self.drinkName = drinkName
        self.volumeConsumedML = volumeConsumedML
        self.pureAlcoholML = pureAlcoholML
        self.calories = calories
    }
}
