// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int
    init(_ value: Int) { self.value = value }
}

@MainActor
func probe_SwiftData_Store_fetch_negative_limit(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let configuration = ModelConfiguration("fetch_negative_limit", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for value in [2, 1, 3] { context.insert(Row(value)) }
        try context.save()
        var descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.value)])
        descriptor.fetchLimit = -1
        r.record("limit", descriptor.fetchLimit)
        r.record("values", try context.fetch(descriptor).map { $0.value })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
