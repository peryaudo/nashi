// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class Included {
    var number: Int = 1
    init() {}
}

@Model
private final class Excluded {
    var number: Int = 2
    init() {}
}

@MainActor
func probe_SwiftData_Store_schema_included_model_save(_ r: Recorder) {
    do {
        let schema = Schema([Included.self, Excluded.self])
        let config = ModelConfiguration("schema_included_model_save", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let included = Excluded()
        context.insert(included)
        try context.save()
        r.record("pending", context.hasChanges)
        r.record("attached", included.modelContext === context)
        r.record("count", try context.fetchCount(FetchDescriptor<Excluded>()))
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
