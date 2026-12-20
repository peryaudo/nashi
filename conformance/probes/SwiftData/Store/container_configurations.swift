// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class FirstRecord {
    var number: Int = 0
    init() {}
}

@Model
private final class SecondRecord {
    var number: Int = 0
    init() {}
}

@MainActor
func probe_SwiftData_Store_container_configurations(_ r: Recorder) {
    do {
        let schema = Schema([FirstRecord.self, SecondRecord.self])
        let first = ModelConfiguration("first_partition", schema: Schema([FirstRecord.self]), isStoredInMemoryOnly: true)
        let second = ModelConfiguration("second_partition", schema: Schema([SecondRecord.self]), isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [first, second])
        r.record("count", container.configurations.count)
        r.record("names", container.configurations.map { $0.name }.sorted())
        let context = ModelContext(container)
        context.insert(FirstRecord())
        context.insert(SecondRecord())
        try context.save()
        r.record("counts", [try context.fetchCount(FetchDescriptor<FirstRecord>()), try context.fetchCount(FetchDescriptor<SecondRecord>())])
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
