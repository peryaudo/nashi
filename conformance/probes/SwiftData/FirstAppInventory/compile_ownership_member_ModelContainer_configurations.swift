// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelContainer_configurations(_ r: Recorder) {
    let reference = { (container: SwiftData.ModelContainer) -> Set<SwiftData.ModelConfiguration> in
        container.configurations
    }
    _ = reference
    r.record("compiles", true)
}
