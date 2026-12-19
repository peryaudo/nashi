// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipFetchModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_type_FetchDescriptor(_ r: Recorder) {
    _ = SwiftData.FetchDescriptor<FirstAppOwnershipFetchModel>.self
    r.record("compiles", true)
}
