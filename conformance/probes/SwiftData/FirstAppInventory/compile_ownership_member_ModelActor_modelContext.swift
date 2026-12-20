// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.ModelActor
private actor FirstAppOwnershipContextActor {
    func referenceContext() -> SwiftData.ModelContext {
        self.modelContext
    }
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelActor_modelContext(_ r: Recorder) {
    _ = FirstAppOwnershipContextActor.self
    r.record("compiles", true)
}
