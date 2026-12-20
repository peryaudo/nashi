// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int = 1
    init() {}
}

private func shape(_ value: Any) -> Any {
    if let object = value as? [String: Any] {
        return object.mapValues { shape($0) }
    }
    if let array = value as? [Any] {
        return array.map { shape($0) }
    }
    if value is String { return "string" }
    if value is NSNull { return "null" }
    return "scalar"
}

@MainActor
func probe_SwiftData_Store_identifier_coding_saved(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("identifier_coding_saved", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let row = Row()
        context.insert(row)
        try context.save()
        let original = row.persistentModelID
        let data = try JSONEncoder().encode(original)
        r.record("shape", shape(try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)))
        let decoded = try JSONDecoder().decode(PersistentIdentifier.self, from: data)
        r.record("identity", [decoded == original, decoded.id == original.id, decoded.storeIdentifier == original.storeIdentifier, decoded.entityName == original.entityName])
        r.record("order", [decoded < original, original < decoded])
        let registered: Row? = context.registeredModel(for: decoded)
        r.record("registered", registered === row)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
