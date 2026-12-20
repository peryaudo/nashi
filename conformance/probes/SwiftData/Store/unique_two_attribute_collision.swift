// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    @Attribute(.unique) var code: Int
    @Attribute(.unique) var name: String
    var label: String
    init(_ code: Int, _ name: String, _ label: String) {
        self.code = code
        self.name = name
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_unique_two_attribute_collision(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unique_two_attribute_collision", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Row(1, "one", "first")
        let second = Row(2, "two", "second")
        context.insert(first)
        context.insert(second)
        try context.save()
        let incoming = Row(1, "two", "incoming")
        context.insert(incoming)
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("errorType", String(describing: type(of: error)))
            r.record("errorDomain", nsError.domain)
            r.record("errorCode", nsError.code)
        }
        let reader = ModelContext(container)
        let rows = try reader.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.code), SortDescriptor(\Row.name), SortDescriptor(\Row.label)]))
        r.record("storedCodes", rows.map { $0.code })
        r.record("storedNames", rows.map { $0.name })
        r.record("storedLabels", rows.map { $0.label })
        r.record("storedIdentity", rows.map { [$0.persistentModelID == first.persistentModelID, $0.persistentModelID == second.persistentModelID] })
    } catch {
        r.record("setupOrFetchError", String(describing: type(of: error)))
    }
}
