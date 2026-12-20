// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var label: String
    init(_ label: String) { self.label = label }
}

@MainActor
func probe_SwiftData_Store_context_model_known_identifier(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("context_model_known_identifier", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let original = Row("original")
        first.insert(original)
        try first.save()
        let identifier = original.persistentModelID
        let registeredBefore: Row? = second.registeredModel(for: identifier)
        r.record("registeredBefore", registeredBefore != nil)
        let model = second.model(for: identifier)
        let row = model as? Row
        r.record("typed", row != nil)
        r.record("attached", row?.modelContext === second)
        r.record("identifierMatches", row?.persistentModelID == identifier)
        r.record("label", row?.label)
        let registeredAfter: Row? = second.registeredModel(for: identifier)
        r.record("registeredAfter", registeredAfter === row && row != nil)
        let fetched = try second.fetch(FetchDescriptor<Row>())
        r.record("sameFetched", fetched.map { $0 === row })
    } catch {
        r.record("setupError", String(describing: type(of: error)))
    }
}
