// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelContext_insert(_ r: Recorder) {
    func reference<Model: PersistentModel>(_ context: SwiftData.ModelContext, _ entity: Model) -> Void {
        context.insert(entity)
    }
    r.record("compiles", true)
}
