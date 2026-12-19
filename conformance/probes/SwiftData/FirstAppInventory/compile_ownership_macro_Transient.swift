// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipTransient {
    @SwiftData.Transient var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_macro_Transient(_ r: Recorder) {
    _ = FirstAppOwnershipTransient.self
    r.record("compiles", true)
}
