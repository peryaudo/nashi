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
func probe_SwiftData_Store_fetch_identity(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("fetch_identity", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let a = Row(1, "a")
        context.insert(a)
        try context.save()
        let descriptor = FetchDescriptor<Row>()
        let first = try context.fetch(descriptor)
        let second = try context.fetch(descriptor)
        r.record("identical", [first.first === a, first.first === second.first])
        r.record("identifiers", try context.fetchIdentifiers(descriptor) == [a.persistentModelID])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
