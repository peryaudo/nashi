// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_predicate_conditional(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("predicate_conditional", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let saved = [Row(1, "Café"), Row(2, "CAFETERIA"), Row(3, "Tea"), Row(4, "")]
        for row in saved { context.insert(row) }
        try context.save()
        let needle = ""
        let predicate = #Predicate<Row> { row in
            if needle.isEmpty { return true }
            else { return row.label.localizedStandardContains(needle) }
        }
        let descriptor = FetchDescriptor<Row>(predicate: predicate, sortBy: [SortDescriptor(\Row.number)])
        func observe(_ key: String, _ rows: [Row]) throws {
            r.record(key + ".evaluated", try rows.filter { try predicate.evaluate($0) }.map { $0.number })
            do { r.record(key + ".store", try context.fetch(descriptor).map { $0.number }) }
            catch { r.record(key + ".error", String(describing: type(of: error)))
                r.record(key + ".unsupported", (error as? SwiftDataError) == .unsupportedPredicate)
            }
        }
        try observe("saved", saved)
        for row in saved { context.delete(row) }
        try context.save()
        let pending = [Row(1, "Café"), Row(2, "CAFETERIA"), Row(3, "Tea"), Row(4, "")]
        for row in pending { context.insert(row) }
        try observe("pending", pending)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
