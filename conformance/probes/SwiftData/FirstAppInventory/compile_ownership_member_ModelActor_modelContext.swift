// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelActor_modelContext(_ r: Recorder) {
    func reference<A: SwiftData.ModelActor>(_ actor: isolated A) -> SwiftData.ModelContext {
        actor.modelContext
    }
    r.record("compiles", true)
}
