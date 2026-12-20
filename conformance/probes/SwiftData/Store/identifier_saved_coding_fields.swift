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
func probe_SwiftData_Store_identifier_saved_coding_fields(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("identifier_saved_coding_fields", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        let row = Row()
        context.insert(row)
        try context.save()
        let identifier = row.persistentModelID
        let data = try JSONEncoder().encode(identifier)
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let fields = root?["implementation"] as? [String: Any]
        r.record("implementationObject", fields != nil)
        r.record("entityNameMatches", fields?["entityName"] as? String == identifier.entityName)
        r.record("storeIdentifierMatches", fields?["storeIdentifier"] as? String == identifier.storeIdentifier)
        r.record("hasPrimaryKey", fields?["primaryKey"] != nil)
        r.record("hasURI", fields?["uriRepresentation"] is String)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
