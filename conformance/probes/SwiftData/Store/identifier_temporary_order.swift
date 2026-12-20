// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    init(_ number: Int) { self.number = number }
}

@MainActor
func probe_SwiftData_Store_identifier_temporary_order(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("identifier_temporary_order", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Row(1)
        let second = Row(2)
        let a = first.persistentModelID
        let b = second.persistentModelID
        r.record("self", [a < a, a == a])
        r.record("distinct", a != b)
        r.record("strictOrder", (a < b) != (b < a))
        r.record("repeatedOrder", (a < b) == (first.persistentModelID < second.persistentModelID))
        context.insert(first)
        context.insert(second)
        try context.save()
        let saved = first.persistentModelID
        r.record("temporaryVersusSaved", [a < saved, a == saved, saved < a])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
