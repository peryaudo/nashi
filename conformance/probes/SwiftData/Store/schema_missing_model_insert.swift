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
func probe_SwiftData_Store_schema_missing_model_insert(_ r: Recorder) {
    do {
        let schema = Schema([Included.self])
        let config = ModelConfiguration("schema_missing_model_insert", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let excluded = Excluded()
        context.insert(excluded)
        r.record("attached", excluded.modelContext === context)
        r.record("pending", context.hasChanges)
        r.record("inserted", context.insertedModelsArray.count)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
