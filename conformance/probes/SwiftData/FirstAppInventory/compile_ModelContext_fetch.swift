// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContext_fetch(_ r: Recorder) {
    func reference<Model: PersistentModel>(
        _ context: ModelContext, _ descriptor: FetchDescriptor<Model>
    ) throws -> [Model] {
        try context.fetch(descriptor)
    }
    r.record("compiles", true)
}
