// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContainer_mainContext(_ r: Recorder) {
    let reference: @MainActor (ModelContainer) -> ModelContext = { container in
        container.mainContext
    }
    _ = reference
    r.record("compiles", true)
}
