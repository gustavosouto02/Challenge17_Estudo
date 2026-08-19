//
//  DrinkCategory.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import Foundation

enum DrinkCategory: String, Codable, CaseIterable{
    case destilados = "Destilados"
    case cervejas = "Cervejas"
    case vinhos = "Vinhos"
    case shotsLicores = "Shots & Licores"
    case drinksProntos = "Drinks Prontos"
    case coqueteis = "Coquetéis"
}
