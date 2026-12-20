// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelConfiguration_name(_ r: Recorder) {
    let reference = { (configuration: SwiftData.ModelConfiguration) -> String in configuration.name }
    _ = reference
    r.record("compiles", true)
}
