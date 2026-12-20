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
func probe_SwiftData_Store_context_visibility(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("context_visibility", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let a = Row(1, "original")
        context.insert(a)
        try context.save()
        let other = ModelContext(container)
        let held = try other.fetch(FetchDescriptor<Row>())[0]
        a.label = "updated"
        try context.save()
        r.record("held", held.label)
        let fetched = try other.fetch(FetchDescriptor<Row>())[0]
        r.record("fetched", fetched.label)
        r.record("same", held === fetched)
        held.label = "other"
        a.label = "first"
        try context.save()
        try other.save()
        let third = ModelContext(container)
        r.record("final", try third.fetch(FetchDescriptor<Row>()).map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
