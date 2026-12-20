// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_Schema_Version_init(_ r: Recorder) {
    let reference = { SwiftData.Schema.Version(1, 0, 0) }
    _ = reference
    r.record("compiles", true)
}
