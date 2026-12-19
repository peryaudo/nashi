// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelConfiguration_init(_ r: Recorder) {
    let reference = { (schema: SwiftData.Schema) in
        SwiftData.ModelConfiguration("Ownership", schema: schema, isStoredInMemoryOnly: true)
    }
    _ = reference
    r.record("compiles", true)
}
