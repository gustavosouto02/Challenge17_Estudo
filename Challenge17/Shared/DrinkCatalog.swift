//
//  DrinkCatalog.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation

struct DrinkCatalog {
    static let allDrinks: [DrinkModel] = [
        // MARK: - Destilados
        DrinkModel(name: "Vodka", category: .destilados, defaultVolumeML: 50, availableVolumesML: [50, 100, 150], abv: 0.40, pureAlcoholPerML: 0.40, kcalPerML: 2.30, iconName: "wineglass"),
        DrinkModel(name: "Whisky", category: .destilados, defaultVolumeML: 50, availableVolumesML: [50, 100, 150], abv: 0.40, pureAlcoholPerML: 0.40, kcalPerML: 2.30, iconName: "wineglass"),
        DrinkModel(name: "Gin", category: .destilados, defaultVolumeML: 50, availableVolumesML: [50, 100, 150], abv: 0.40, pureAlcoholPerML: 0.40, kcalPerML: 2.30, iconName: "wineglass"),
        DrinkModel(name: "Rum", category: .destilados, defaultVolumeML: 50, availableVolumesML: [50, 100, 150], abv: 0.40, pureAlcoholPerML: 0.40, kcalPerML: 2.30, iconName: "wineglass"),
        DrinkModel(name: "Cachaça", category: .destilados, defaultVolumeML: 50, availableVolumesML: [50, 100, 150], abv: 0.39, pureAlcoholPerML: 0.39, kcalPerML: 2.30, iconName: "wineglass"),
        DrinkModel(name: "Tequila", category: .destilados, defaultVolumeML: 50, availableVolumesML: [50, 100, 150], abv: 0.39, pureAlcoholPerML: 0.39, kcalPerML: 2.20, iconName: "wineglass"),
        DrinkModel(name: "Conhaque", category: .destilados, defaultVolumeML: 50, availableVolumesML: [50, 100, 150], abv: 0.38, pureAlcoholPerML: 0.38, kcalPerML: 2.20, iconName: "wineglass"),
        
        // MARK: - Cervejas
        DrinkModel(name: "Cerveja Pilsen / Lager", category: .cervejas, defaultVolumeML: 330, availableVolumesML: [330, 600, 1000], abv: 0.048, pureAlcoholPerML: 0.048, kcalPerML: 0.41, iconName: "wineglass"),
        
        // MARK: - Vinhos
        DrinkModel(name: "Vinho Tinto / Branco", category: .vinhos, defaultVolumeML: 150, availableVolumesML: [150, 200, 750], abv: 0.125, pureAlcoholPerML: 0.125, kcalPerML: 0.83, iconName: "wineglass"),
        
        // MARK: - Shots & Licores
        DrinkModel(name: "Licor 43", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.31, pureAlcoholPerML: 0.31, kcalPerML: 3.50, iconName: "wineglass"),
        DrinkModel(name: "Amarula", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.17, pureAlcoholPerML: 0.17, kcalPerML: 3.30, iconName: "wineglass"),
        DrinkModel(name: "Don Luiz", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.15, pureAlcoholPerML: 0.15, kcalPerML: 3.20, iconName: "wineglass"),
        DrinkModel(name: "Ballena", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.16, pureAlcoholPerML: 0.16, kcalPerML: 2.40, iconName: "wineglass"),
        DrinkModel(name: "Campari", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.285, pureAlcoholPerML: 0.285, kcalPerML: 2.40, iconName: "wineglass"),
        DrinkModel(name: "Catuaba", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 150, 300], abv: 0.14, pureAlcoholPerML: 0.14, kcalPerML: 1.30, iconName: "wineglass"),
        DrinkModel(name: "Bananinha", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.20, pureAlcoholPerML: 0.20, kcalPerML: 2.60, iconName: "wineglass"),
        DrinkModel(name: "Canelinha", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.20, pureAlcoholPerML: 0.20, kcalPerML: 2.60, iconName: "wineglass"),
        DrinkModel(name: "Fiufiu", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.14, pureAlcoholPerML: 0.14, kcalPerML: 2.40, iconName: "wineglass"),
        DrinkModel(name: "Paratudo", category: .shotsLicores, defaultVolumeML: 50, availableVolumesML: [50, 100], abv: 0.14, pureAlcoholPerML: 0.14, kcalPerML: 1.40, iconName: "wineglass"),
        
        // MARK: - Drinks Prontos (RTD) - Volumes fixos de fábrica
        DrinkModel(name: "Skol Beats Senses", category: .drinksProntos, defaultVolumeML: 269, availableVolumesML: [269], abv: 0.079, pureAlcoholPerML: 0.079, kcalPerML: 0.63, iconName: "wineglass"),
        DrinkModel(name: "Beats GT", category: .drinksProntos, defaultVolumeML: 269, availableVolumesML: [269], abv: 0.079, pureAlcoholPerML: 0.079, kcalPerML: 0.52, iconName: "wineglass"),
        DrinkModel(name: "Smirnoff Ice", category: .drinksProntos, defaultVolumeML: 275, availableVolumesML: [275], abv: 0.05, pureAlcoholPerML: 0.05, kcalPerML: 0.63, iconName: "wineglass"),
        DrinkModel(name: "51 Ice", category: .drinksProntos, defaultVolumeML: 275, availableVolumesML: [275], abv: 0.055, pureAlcoholPerML: 0.055, kcalPerML: 0.60, iconName: "wineglass"),
        DrinkModel(name: "Cabaré Ice", category: .drinksProntos, defaultVolumeML: 275, availableVolumesML: [275], abv: 0.05, pureAlcoholPerML: 0.05, kcalPerML: 0.58, iconName: "wineglass"),
        DrinkModel(name: "Schweppes Mixed", category: .drinksProntos, defaultVolumeML: 269, availableVolumesML: [269], abv: 0.05, pureAlcoholPerML: 0.05, kcalPerML: 0.55, iconName: "wineglass"),
        DrinkModel(name: "Xeque Mate", category: .drinksProntos, defaultVolumeML: 355, availableVolumesML: [355], abv: 0.079, pureAlcoholPerML: 0.079, kcalPerML: 0.59, iconName: "wineglass"),
        DrinkModel(name: "Ousadia", category: .drinksProntos, defaultVolumeML: 500, availableVolumesML: [500], abv: 0.135, pureAlcoholPerML: 0.135, kcalPerML: 0.90, iconName: "wineglass"),
        DrinkModel(name: "Mansão Maromba", category: .drinksProntos, defaultVolumeML: 500, availableVolumesML: [500], abv: 0.135, pureAlcoholPerML: 0.135, kcalPerML: 0.90, iconName: "wineglass"),
        
        // MARK: - Coquetéis e Combos
        // Misturas dinâmicas pré-calculadas por mL (baseado no mix padrão: 50ml álcool + 250/200ml misturador)
        DrinkModel(name: "Vodka + Energético", category: .coqueteis, defaultVolumeML: 300, availableVolumesML: [300, 350], abv: 0.066, pureAlcoholPerML: 0.066, kcalPerML: 0.75, iconName: "wineglass"),
        DrinkModel(name: "Whisky + Energético", category: .coqueteis, defaultVolumeML: 300, availableVolumesML: [300, 350], abv: 0.066, pureAlcoholPerML: 0.066, kcalPerML: 0.75, iconName: "wineglass"),
        DrinkModel(name: "Gin Tônica", category: .coqueteis, defaultVolumeML: 250, availableVolumesML: [250, 300], abv: 0.08, pureAlcoholPerML: 0.08, kcalPerML: 0.74, iconName: "wineglass"),
        DrinkModel(name: "Caipirinha", category: .coqueteis, defaultVolumeML: 300, availableVolumesML: [300, 500, 700], abv: 0.065, pureAlcoholPerML: 0.065, kcalPerML: 0.83, iconName: "wineglass"),
        
        // Clássicos padronizados
        DrinkModel(name: "Martini", category: .coqueteis, defaultVolumeML: 50, availableVolumesML: [50], abv: 0.155, pureAlcoholPerML: 0.155, kcalPerML: 1.60, iconName: "wineglass"),
        DrinkModel(name: "Cosmopolitan", category: .coqueteis, defaultVolumeML: 150, availableVolumesML: [150], abv: 0.20, pureAlcoholPerML: 0.20, kcalPerML: 1.20, iconName: "wineglass"),
        DrinkModel(name: "Bloody Mary", category: .coqueteis, defaultVolumeML: 250, availableVolumesML: [250], abv: 0.10, pureAlcoholPerML: 0.10, kcalPerML: 0.56, iconName: "wineglass"),
        DrinkModel(name: "Moscow Mule", category: .coqueteis, defaultVolumeML: 200, availableVolumesML: [200], abv: 0.10, pureAlcoholPerML: 0.10, kcalPerML: 1.10, iconName: "wineglass"),
        DrinkModel(name: "Aperol Spritz", category: .coqueteis, defaultVolumeML: 200, availableVolumesML: [200], abv: 0.11, pureAlcoholPerML: 0.11, kcalPerML: 0.80, iconName: "icon_wine"),
        DrinkModel(name: "Sex on the Beach", category: .coqueteis, defaultVolumeML: 250, availableVolumesML: [250], abv: 0.12, pureAlcoholPerML: 0.12, kcalPerML: 0.96, iconName: "wineglass"),
        DrinkModel(name: "Piña Colada", category: .coqueteis, defaultVolumeML: 250, availableVolumesML: [250], abv: 0.13, pureAlcoholPerML: 0.13, kcalPerML: 1.40, iconName: "wineglass"),
        DrinkModel(name: "Pink Lemonade c/ Vodka", category: .coqueteis, defaultVolumeML: 250, availableVolumesML: [250], abv: 0.08, pureAlcoholPerML: 0.08, kcalPerML: 0.72, iconName: "wineglass")
    ]
}
