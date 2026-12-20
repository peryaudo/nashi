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
func probe_SwiftData_Store_unique_modify_collision(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unique_modify_collision", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let a = Row(1, "a")
        let b = Row(2, "b")
        context.insert(a)
        context.insert(b)
        try context.save()
        b.number = 1
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            r.record("errorType", String(describing: type(of: error)))
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        let other = ModelContext(container)
        r.record("labels", try other.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label)])).map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
