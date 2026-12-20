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
func probe_SwiftData_Store_container_isolation(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("container_isolation", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let other = try ModelContainer(for: schema, configurations: [config])
        context.insert(Row(1, "first"))
        try context.save()
        let second = ModelContext(other)
        r.record("equalContainers", container == other)
        r.record("counts", [try context.fetchCount(FetchDescriptor<Row>()), try second.fetchCount(FetchDescriptor<Row>())])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
