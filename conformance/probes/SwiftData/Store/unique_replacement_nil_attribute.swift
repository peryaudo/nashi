// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    @Attribute(.unique) var code: Int
    var note: String?
    init(_ code: Int, _ note: String?) { self.code = code; self.note = note }
}

@MainActor
func probe_SwiftData_Store_unique_replacement_nil_attribute(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unique_replacement_nil_attribute", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let original = Row(1, "stored note")
        context.insert(original)
        try context.save()
        let identifier = original.persistentModelID
        let incoming = Row(1, nil)
        context.insert(incoming)
        try context.save()
        r.record("heldNotes", [original.note, incoming.note])
        let reader = ModelContext(container)
        let rows = try reader.fetch(FetchDescriptor<Row>())
        r.record("storedNotes", rows.map { $0.note })
        r.record("storedIdentity", rows.map { $0.persistentModelID == identifier })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
