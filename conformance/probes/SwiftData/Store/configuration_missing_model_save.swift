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
func probe_SwiftData_Store_configuration_missing_model_save(_ r: Recorder) {
    let schema = Schema([Included.self, OutsideConfiguration.self])
    let partition = Schema([Included.self])
    let config = ModelConfiguration("configuration_missing_model_save", schema: partition, isStoredInMemoryOnly: true)
    do {
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let model = OutsideConfiguration()
        context.insert(model)
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("saveErrorType", String(describing: type(of: error)))
            r.record("saveErrorDomain", nsError.domain)
            r.record("saveErrorCode", nsError.code)
        }
        r.record("attached", model.modelContext === context)
        r.record("pending", context.hasChanges)
    } catch {
        let nsError = error as NSError
        r.record("setupErrorType", String(describing: type(of: error)))
        r.record("setupErrorDomain", nsError.domain)
        r.record("setupErrorCode", nsError.code)
    }
}
