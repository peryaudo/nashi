// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_Schema_Attribute_Option_unique(_ r: Recorder) {
    let reference: () -> Schema.Attribute.Option = { Schema.Attribute.Option.unique }
    _ = reference
    r.record("compiles", true)
}
