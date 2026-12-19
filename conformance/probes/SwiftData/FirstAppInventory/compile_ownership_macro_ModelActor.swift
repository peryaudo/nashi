// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.ModelActor
private actor FirstAppOwnershipActor {}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_macro_ModelActor(_ r: Recorder) {
    _ = FirstAppOwnershipActor.self
    r.record("compiles", true)
}
