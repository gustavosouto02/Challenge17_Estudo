//
//  DrinkModel.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import Foundation

struct DrinkModel: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let category: DrinkCategory
    let defaultVolumeML: Double
    let availableVolumesML: [Double] // Ex: [50, 100, 150]
    let abv: Double // Porcentagem de Álcool. Ex: 0.40 para 40% (Vodka)
    let pureAlcoholPerML: Double // mL de álcool puro a cada 1mL da bebida
    let kcalPerML: Double
    let iconName: String // Ícone do SF Symbols para UI
    
    
    init(id: UUID = UUID(), name: String, category: DrinkCategory, defaultVolumeML: Double,availableVolumesML: [Double] = [], abv: Double, pureAlcoholPerML: Double, kcalPerML: Double, iconName: String = "wineglass") {
        self.id = id
        self.name = name
        self.category = category
        self.defaultVolumeML = defaultVolumeML
        self.availableVolumesML = availableVolumesML
        self.abv = abv
        self.pureAlcoholPerML = pureAlcoholPerML
        self.kcalPerML = kcalPerML
        self.iconName = iconName
    }
}

