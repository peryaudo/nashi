// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_macro_Model(_ r: Recorder) {
    _ = FirstAppOwnershipModel.self
    r.record("compiles", true)
}
