// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipAttribute {
    @SwiftData.Attribute(.unique) var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_macro_Attribute(_ r: Recorder) {
    _ = FirstAppOwnershipAttribute.self
    r.record("compiles", true)
}
