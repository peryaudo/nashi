// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Included {
    var value: Int = 1
    init() {}
}

@Model
private final class OutsideConfiguration {
    var value: Int = 2
    init() {}
}

@MainActor
func probe_SwiftData_Store_configuration_matching_model_save(_ r: Recorder) {
    let schema = Schema([Included.self, OutsideConfiguration.self])
    let first = ModelConfiguration("matching_model_first", schema: Schema([Included.self]), isStoredInMemoryOnly: true)
    let second = ModelConfiguration("matching_model_second", schema: Schema([OutsideConfiguration.self]), isStoredInMemoryOnly: true)
    do {
        let container = try ModelContainer(for: schema, configurations: [first, second])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let model = OutsideConfiguration()
        context.insert(model)
        r.record("pendingBefore", context.hasChanges)
        try context.save()
        r.record("pendingAfter", context.hasChanges)
        r.record("attached", model.modelContext === context)
        let reader = ModelContext(container)
        r.record("values", try reader.fetch(FetchDescriptor<OutsideConfiguration>()).map { $0.value })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
