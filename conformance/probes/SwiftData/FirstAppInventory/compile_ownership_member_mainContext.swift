// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_mainContext(_ r: Recorder) {
    let reference = { (container: SwiftData.ModelContainer) in container.mainContext }
    _ = reference
    r.record("compiles", true)
}
