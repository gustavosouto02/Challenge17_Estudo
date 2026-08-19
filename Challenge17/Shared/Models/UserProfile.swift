//
//  UserProfile.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import Foundation
import HealthKit

struct UserProfile {
    var weightKg: Double
    var biologicalSex: HKBiologicalSex // 1 = Female, 2 = Male, 3 = Other
    
    // Fator de distribuição corporal (r) da fórmula de Widmark
    var widmarkRFactor: Double {
        switch biologicalSex {
        case .female:
            return 0.55
        case .male:
            return 0.68
        default:
            return 0.60 // Valor médio para non-binary/other
        }
    }
}
