//
//  WatchConnectivityManager.swift
//  Challenge17
//
//  Created by gustavo on 18/08/26.
//

import Foundation
import WatchConnectivity
import Observation

@Observable
final class WatchConnectivityManager: NSObject, WCSessionDelegate {
    static let shared = WatchConnectivityManager()
    
    // Lista de bebidas que serão enviadas/recebidas para a "Festa"
    var selectedDrinks: [DrinkModel] = []
    
    private override init() {
        super.init()
        if WCSession.isSupported() {
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    // Envia a configuração inicial da festa para o Watch
    func sendSelectedDrinks(_ drinks: [DrinkModel]) {
        guard WCSession.default.activationState == .activated else { return }
        
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(drinks)
            let dictionary = ["partyDrinks": data]
            
            // Usamos sendMessage para envio imediato (exige que o app do watch esteja aberto/alcançável)
            WCSession.default.sendMessage(dictionary, replyHandler: nil) { error in
                print("❌ Erro ao enviar bebidas pro Watch: \(error.localizedDescription)")
            }
        } catch {
            print("❌ Erro ao encodar bebidas: \(error)")
        }
    }
    
    // MARK: - WCSessionDelegate
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?){
        
        if let error = error {
            print("⚠️ Erro de ativação da Sessão: \(error.localizedDescription)")
        } else {
            print("✅ WCSession ativada no estado: \(activationState.rawValue)")
        }
    }
    
    // Ouve mensagens chegando do outro dispositivo
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        if let drinksData = message["partyDrinks"] as? Data {
            do {
                let decoder = JSONDecoder()
                let drinks = try decoder.decode([DrinkModel].self, from: drinksData)
                
                // Atualizamos a UI sempre na Main Thread
                Task { @MainActor in
                    self.selectedDrinks = drinks
                    print("✅ Bebidas recebidas e configuradas com sucesso!")
                }
            } catch {
                print("❌ Erro ao decodar bebidas: \(error)")
            }
        }
    }
    
    // MARK: - Métodos Obrigatórios Apenas no iOS
    #if os(iOS)
    func sessionDidBecomeInactive(_ session: WCSession) {
        // Usado para transição de troca de Apple Watch pelo usuário (se ele tiver 2 relógios)
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        // Reativa a sessão caso o relógio tenha trocado
        WCSession.default.activate()
    }
    #endif
}
