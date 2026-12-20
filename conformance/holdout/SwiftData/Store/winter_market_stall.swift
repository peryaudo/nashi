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
func probe_SwiftData_Store_winter_market_stall(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("winter_market_stall", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let a = Row(14, "fourteen")
        let b = Row(14, "fourteen")
        let set: Set<Row> = [a]
        r.record("before", [a == a, a == b, a.id == a.persistentModelID, set.contains(a)])
        context.insert(a)
        try context.save()
        let other = ModelContext(container)
        let fetched = try other.fetch(FetchDescriptor<Row>())[0]
        r.record("after", [a == fetched, a.hashValue == fetched.hashValue, a.id == a.persistentModelID, set.contains(a), a === fetched])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
