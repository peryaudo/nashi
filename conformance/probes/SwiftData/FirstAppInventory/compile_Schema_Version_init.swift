// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_Schema_Version_init(_ r: Recorder) {
    let reference: (Int, Int, Int) -> Schema.Version = Schema.Version.init(_:_:_:)
    _ = reference
    r.record("compiles", true)
}
