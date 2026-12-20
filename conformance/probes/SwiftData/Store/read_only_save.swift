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
func probe_SwiftData_Store_read_only_save(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("read_only_save", schema: schema, isStoredInMemoryOnly: true, allowsSave: false)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        context.insert(Row(1, "one"))
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            r.record("errorType", String(describing: type(of: error)))
            r.record("validation", (error as? SwiftDataError) == .modelValidationFailure)
        }
        r.record("pending", context.hasChanges)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
