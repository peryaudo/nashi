// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_container_context(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("container_context", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let main = container.mainContext
        r.record("schemaIdentity", container.schema === schema)
        r.record("configurations", container.configurations.map { $0.name }.sorted())
        r.record("mainIdentity", main === container.mainContext)
        r.record("autosave", [main.autosaveEnabled, context.autosaveEnabled])
        r.record("containerIdentity", context.container === container)
        r.record("contextEquality", [context == context, context == main])
        r.record("containerEquality", container == container)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
