// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_type_ModelContainer(_ r: Recorder) {
    _ = SwiftData.ModelContainer.self
    r.record("compiles", true)
}
