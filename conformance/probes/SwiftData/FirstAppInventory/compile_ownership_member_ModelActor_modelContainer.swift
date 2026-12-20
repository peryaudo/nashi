// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.ModelActor
private actor FirstAppOwnershipContainerActor {
    func referenceContainer() -> SwiftData.ModelContainer {
        self.modelContainer
    }
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelActor_modelContainer(_ r: Recorder) {
    _ = FirstAppOwnershipContainerActor.self
    r.record("compiles", true)
}
