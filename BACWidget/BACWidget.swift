//
//  BACWidget.swift
//  BACWidget
//
//  Created by gustavo on 27/08/26.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), bac: 0.05)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), bac: 0.08)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        // Num cenário real, nós leríamos o último evento de bebida do UserDefaults
        // partilhado através de um App Group (ex: group.challenge17).
        // Tenta ler do App Group. Se não conseguir (ou se o widget estiver no mesmo target), usa o standard.
        let groupDefaults = UserDefaults(suiteName: "group.challenge17")
        let currentBAC = groupDefaults?.double(forKey: "currentBAC") ?? UserDefaults.standard.double(forKey: "currentBAC")
        
        let entry = SimpleEntry(date: Date(), bac: currentBAC)
        
        // Atualiza a cada 30 minutos ou quando o app principal forçar um refresh via WidgetCenter
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let bac: Double
}

struct BACWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack {
                    Image(systemName: "wineglass.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.blue)
                    
                    Text(String(format: "%.2f", entry.bac))
                        .font(.system(size: 14, weight: .bold))
                }
            }
            .widgetURL(URL(string: "challenge17://addDrink"))
            
        case .accessoryRectangular:
            HStack {
                VStack(alignment: .leading) {
                    Text("Taxa de Álcool")
                        .font(.headline)
                    Text(String(format: "%.2f%%", entry.bac))
                        .font(.caption)
                }
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
            .widgetURL(URL(string: "challenge17://addDrink"))
            
        default:
            Text(String(format: "BAC: %.2f", entry.bac))
                .widgetURL(URL(string: "challenge17://addDrink"))
        }
    }
}

struct BACWidget: Widget {
    let kind: String = "BACWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(watchOS 10.0, *) {
                BACWidgetEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                BACWidgetEntryView(entry: entry)
            }
        }
        .configurationDisplayName("Taxa de Álcool")
        .description("Acompanhe o seu BAC e adicione bebidas rápido.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular])
    }
}
