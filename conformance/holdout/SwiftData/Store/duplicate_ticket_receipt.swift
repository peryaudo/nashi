// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    @Attribute(.unique) var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_duplicate_ticket_receipt(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("duplicate_ticket_receipt", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let a = Row(8, "early")
        context.insert(a)
        try context.save()
        let original = a.persistentModelID
        let b = Row(8, "late")
        context.insert(b)
        func state(_ key: String) throws {
            let rows = try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label)]))
            r.record(key + ".labels", rows.map { $0.label })
            r.record(key + ".identityA", rows.map { $0 === a })
            r.record(key + ".identityB", rows.map { $0 === b })
            r.record(key + ".identifier", rows.map { $0.persistentModelID == original })
            r.record(key + ".detached", [a.modelContext == nil, b.modelContext == nil])
            r.record(key + ".deleted", [a.isDeleted, b.isDeleted])
            r.record(key + ".ownValues", [a.label, b.label])
        }
        try state("before")
        try context.save()
        try state("after")
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
