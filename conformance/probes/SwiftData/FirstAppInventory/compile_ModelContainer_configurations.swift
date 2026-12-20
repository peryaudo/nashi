// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContainer_configurations(_ r: Recorder) {
    let reference: (ModelContainer) -> Void = { container in
        let configurations: Set<ModelConfiguration> = container.configurations
        container.configurations = configurations
    }
    _ = reference
    r.record("compiles", true)
}
