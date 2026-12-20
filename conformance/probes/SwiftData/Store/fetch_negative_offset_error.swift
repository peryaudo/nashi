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
func probe_SwiftData_Store_fetch_negative_offset_error(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let configuration = ModelConfiguration("fetch_negative_offset_error", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for value in [2, 1, 3] { context.insert(Row(value)) }
        try context.save()
        var descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.value)])
        descriptor.fetchLimit = 2
        descriptor.fetchOffset = -1
        do {
            r.record("values", try context.fetch(descriptor).map { $0.value })
        } catch {
            r.record("errorType", String(describing: type(of: error)))
            let nsError = error as NSError
            r.record("errorDomain", nsError.domain)
            r.record("errorCode", nsError.code)
        }
    } catch {
        r.record("setupError", String(describing: type(of: error)))
    }
}
