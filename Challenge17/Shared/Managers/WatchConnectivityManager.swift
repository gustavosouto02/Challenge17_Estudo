//
//  WatchConnectivityManager.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import Foundation
import WatchConnectivity
import Observation

struct TransferableArsenal: Codable, Identifiable, Equatable {
    let id: UUID
    let name: String
    let drinks: [DrinkModel]
}

@Observable
final class WatchConnectivityManager: NSObject, WCSessionDelegate {
    static let shared = WatchConnectivityManager()
    
    // Agora o Manager apenas reage aos comandos e a UI decide o que fazer.
    var remoteDrinksStart: [DrinkModel] = []
    var isRemotePartyStarted = false
    var lastReceivedDrinkEvent: DrinkEvent?
    var shouldEndParty = false
    var receivedArsenals: [TransferableArsenal]? = nil

    
    private override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    // MARK: - Envio (Transmitindo Ações)
    
    /// 1. Avisa o outro dispositivo que a festa começou com o Arsenal X
    func sendStartPartyCommand(with arsenal: [DrinkModel]) {
        
        do {
            let data = try JSONEncoder().encode(arsenal)
            let message: [String: Any] = ["command": "START_PARTY", "arsenalData": data]
            WCSession.default.sendMessage(message, replyHandler: nil)
        } catch {
            print("Erro ao encodar: \(error)")
        }
    }
    
    /// 2. Avisa o outro dispositivo que uma bebida acabou de ser tomada
    func sendDrinkEvent(_ event: DrinkEvent) {
        guard WCSession.default.isReachable else { return }
        
        // Criamos um DTO rápido porque DrinkEvent é @Model (SwiftData) e exige Codable
        let eventPayload: [String: Any] = [
            "command": "REGISTER_DRINK",
            "name": event.drinkName,
            "volume": event.volumeConsumedML,
            "pureAlcohol": event.pureAlcoholML,
            "calories": event.calories,
            "timestamp": event.timestamp.timeIntervalSince1970
        ]
        
        WCSession.default.sendMessage(eventPayload, replyHandler: nil)
    }
    
    // MARK: - Recebimento (WCSessionDelegate)
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        guard let command = message["command"] as? String else { return }
        
        Task { @MainActor in
            switch command {
            case "START_PARTY":
                if let data = message["arsenalData"] as? Data,
                   let drinks = try? JSONDecoder().decode([DrinkModel].self, from: data) {
                    self.remoteDrinksStart = drinks
                    self.isRemotePartyStarted = true
                    print("📲 O outro dispositivo iniciou a festa!")
                }
                
            case "REGISTER_DRINK":
                if let name = message["name"] as? String,
                   let volume = message["volume"] as? Double,
                   let pureAlcohol = message["pureAlcohol"] as? Double,
                   let calories = message["calories"] as? Double,
                   let timestampRaw = message["timestamp"] as? TimeInterval {
                    
                    let date = Date(timeIntervalSince1970: timestampRaw)
                    let newEvent = DrinkEvent(timestamp: date, drinkName: name, volumeConsumedML: volume, pureAlcoholML: pureAlcohol, calories: calories)
                    
                    self.lastReceivedDrinkEvent = newEvent
                    print("📲 Gole recebido do outro dispositivo!")
                }
                
            case "END_PARTY":
                self.isRemotePartyStarted = false // Isso fecha o sheet do relógio
                self.shouldEndParty = true // Avisa o iPhone pra voltar pra lista
                print("📲 O outro dispositivo encerrou a festa!")
                
            default:
                break
            }
        }
    }
    
    // encerrar festa
    func sendEndPartyCommand() {
        let message: [String: Any] = ["command": "END_PARTY"]
        WCSession.default.sendMessage(message, replyHandler: nil)
    }

    // enviar arsenais atualizados
    func sendArsenals(_ arsenals: [DrinkArsenal]) {
        let transferable = arsenals.map { TransferableArsenal(id: $0.id, name: $0.name, drinks: $0.drinks) }
        do {
            let data = try JSONEncoder().encode(transferable)
            let context: [String: Any] = ["arsenalsData": data]
            try WCSession.default.updateApplicationContext(context)
        } catch {
            print("Erro ao encodar ou enviar arsenais: \(error)")
        }
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        if let data = applicationContext["arsenalsData"] as? Data,
           let arsenals = try? JSONDecoder().decode([TransferableArsenal].self, from: data) {
            Task { @MainActor in
                self.receivedArsenals = arsenals
                print("📲 Arsenais recebidos via ApplicationContext!")
            }
        }
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}
    
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) { WCSession.default.activate() }
    #endif
}
