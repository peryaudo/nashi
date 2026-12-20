// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    @Attribute(.unique) var code: Int?
    var label: String
    init(_ code: Int?, _ label: String) { self.code = code; self.label = label }
}

@MainActor
func probe_SwiftData_Store_unique_optional_nil(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unique_optional_nil", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Row(nil, "first")
        context.insert(first)
        try context.save()
        let identifier = first.persistentModelID
        let second = Row(nil, "second")
        context.insert(second)
        try context.save()
        let reader = ModelContext(container)
        let rows = try reader.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label)]))
        r.record("labels", rows.map { $0.label })
        r.record("nilCodes", rows.map { $0.code == nil })
        r.record("identity", rows.map { [$0.persistentModelID == identifier, $0.persistentModelID == second.persistentModelID] })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
