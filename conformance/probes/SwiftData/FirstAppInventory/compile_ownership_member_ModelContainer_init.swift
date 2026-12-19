// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelContainer_init(_ r: Recorder) {
    let reference = { (schema: SwiftData.Schema, configuration: SwiftData.ModelConfiguration) in
        try SwiftData.ModelContainer(for: schema, configurations: [configuration])
    }
    _ = reference
    r.record("compiles", true)
}
