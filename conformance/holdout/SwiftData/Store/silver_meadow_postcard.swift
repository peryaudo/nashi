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
func probe_SwiftData_Store_silver_meadow_postcard(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("silver_meadow_postcard", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        let a = Row(14, "fourteen")
        let b = Row(14, "fourteen")
        r.record("before", [a == a, a == b, a.id == a.persistentModelID])
        context.insert(a)
        try context.save()
        let other = ModelContext(container)
        if let fetched = try other.fetch(FetchDescriptor<Row>()).first {
            r.record("after", [a == fetched, a.hashValue == fetched.hashValue, a.id == a.persistentModelID, a === fetched])
        }
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
