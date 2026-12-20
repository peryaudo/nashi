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
func probe_SwiftData_Store_configuration_missing_model_insert(_ r: Recorder) {
    let schema = Schema([Included.self, OutsideConfiguration.self])
    let partition = Schema([Included.self])
    let config = ModelConfiguration("configuration_missing_model_insert", schema: partition, isStoredInMemoryOnly: true)
    do {
        let container = try ModelContainer(for: schema, configurations: [config])
        r.record("containerIncludes", container.schema.entity(for: OutsideConfiguration.self) != nil)
        r.record("configurationIncludes", container.configurations.contains { $0.schema?.entity(for: OutsideConfiguration.self) != nil })
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let model = OutsideConfiguration()
        context.insert(model)
        r.record("attached", model.modelContext === context)
        r.record("pending", context.hasChanges)
        r.record("inserted", context.insertedModelsArray.count)
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
