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
func probe_SwiftData_Store_schema_missing_model_setup(_ r: Recorder) {
    do {
        let schema = Schema([Included.self])
        let config = ModelConfiguration("schema_missing_model_setup", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        let excluded = Excluded()
        r.record("included", schema.entity(for: Included.self) != nil)
        r.record("excluded", schema.entity(for: Excluded.self) != nil)
        r.record("detached", excluded.modelContext == nil)
        r.record("hasChanges", context.hasChanges)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
