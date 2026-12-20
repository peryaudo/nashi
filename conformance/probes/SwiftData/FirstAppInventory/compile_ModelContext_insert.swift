// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContext_insert(_ r: Recorder) {
    func reference<Model: PersistentModel>(_ context: ModelContext, _ model: Model) -> Void {
        context.insert(model)
    }
    r.record("compiles", true)
}
