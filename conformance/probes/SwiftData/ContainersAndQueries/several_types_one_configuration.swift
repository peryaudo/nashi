// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

@Model
private final class Row {
    var rank: Int = 0
    init() {}
}

@Model
private final class Extra {
    var number: Int = 0
    init() {}
}

@MainActor
func probe_SwiftData_ContainersAndQueries_several_types_one_configuration(_ r: Recorder) {
    do {
        let configuration = ModelConfiguration("several_types_one_configuration", isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Row.self, Extra.self, configurations: configuration)
        r.record("entities", container.schema.entities.map { $0.name }.sorted())
        r.record("configurationCount", container.configurations.count)
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Row()
        first.rank = 4
        let second = Extra()
        second.number = 9
        context.insert(first)
        context.insert(second)
        try context.save()
        let reader = ModelContext(container)
        r.record("firstValues", try reader.fetch(FetchDescriptor<Row>()).map { $0.rank })
        r.record("secondValues", try reader.fetch(FetchDescriptor<Extra>()).map { $0.number })
    } catch {
        r.record("error", true)
    }
}
