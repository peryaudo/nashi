// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelActor_modelContainer(_ r: Recorder) {
    func reference<A: SwiftData.ModelActor>(_ actor: A) -> SwiftData.ModelContainer {
        actor.modelContainer
    }
    r.record("compiles", true)
}
