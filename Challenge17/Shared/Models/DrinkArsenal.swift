//
//  DrinkArsenal.swift
//  Challenge17
//
//  Created by gustavo on 19/08/26.
//

import Foundation
import SwiftData

@Model
final class DrinkArsenal {
    var id: UUID
    var name: String // Ex: "Esquenta sertanejo", "Festa eletrônica"
    
    // O SwiftData consegue salvar Arrays de Structs nativamente desde que a struct seja Codable.
    // Como o nosso DrinkModel já é Codable, isso funcionará perfeitamente!
    var drinks: [DrinkModel]
    
    init(id: UUID = UUID(), name: String, drinks: [DrinkModel] = []) {
        self.id = id
        self.name = name
        self.drinks = drinks
    }
}
