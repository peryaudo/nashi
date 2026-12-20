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
func probe_SwiftData_Store_unique_cross_context(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unique_cross_context", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let a = Row(1, "old")
        context.insert(a)
        try context.save()
        let other = ModelContext(container)
        other.insert(Row(1, "new"))
        try other.save()
        r.record("held", a.label)
        r.record("fetched", try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label)])).map { $0.label })
        let third = ModelContext(container)
        r.record("stored", try third.fetch(FetchDescriptor<Row>()).map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
