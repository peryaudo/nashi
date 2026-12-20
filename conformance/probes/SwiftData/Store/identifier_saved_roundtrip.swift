// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int = 1
    init() {}
}

@MainActor
func probe_SwiftData_Store_identifier_saved_roundtrip(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("identifier_saved_roundtrip", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        let row = Row()
        context.insert(row)
        try context.save()
        let original = row.persistentModelID
        let decoded = try JSONDecoder().decode(PersistentIdentifier.self, from: JSONEncoder().encode(original))
        r.record("identity", [original == decoded, original.id == decoded.id, original.storeIdentifier == decoded.storeIdentifier, original.entityName == decoded.entityName])
        r.record("order", [original < decoded, decoded < original])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
