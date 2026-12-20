// SPDX-License-Identifier: Apache-2.0
import Foundation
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
func probe_SwiftData_Store_schema_missing_model_save(_ r: Recorder) {
    do {
        let schema = Schema([Included.self])
        let config = ModelConfiguration("schema_missing_model_save", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let excluded = Excluded()
        context.insert(excluded)
        do {
            try context.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("errorType", String(describing: type(of: error)))
            r.record("errorDomain", nsError.domain)
            r.record("errorCode", nsError.code)
        }
        r.record("pending", context.hasChanges)
        r.record("attached", excluded.modelContext === context)
    } catch {
        r.record("setupError", String(describing: type(of: error)))
    }
}
