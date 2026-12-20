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
func probe_SwiftData_Store_container_duplicate_name(_ r: Recorder) {
    let schema = Schema([FirstRecord.self, SecondRecord.self])
    let first = ModelConfiguration("shared_partition", schema: Schema([FirstRecord.self]), isStoredInMemoryOnly: true)
    let second = ModelConfiguration("shared_partition", schema: Schema([SecondRecord.self]), isStoredInMemoryOnly: true)
    do {
        let container = try ModelContainer(for: schema, configurations: [first, second])
        r.record("count", container.configurations.count)
    } catch {
        r.record("error", String(describing: type(of: error)))
        r.record("duplicate", (error as? SwiftDataError) == .duplicateConfiguration)
    }
}
