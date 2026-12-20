// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    init(_ number: Int) { self.number = number }
}

@MainActor
func probe_SwiftData_Store_identifier_order_twelve_saves(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("identifier_order_twelve_saves", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for number in 1...12 {
            context.insert(Row(number))
            try context.save()
        }
        let rows = try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)]))
        r.record("identifierOrder", rows.sorted { $0.persistentModelID < $1.persistentModelID }.map { $0.number })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
