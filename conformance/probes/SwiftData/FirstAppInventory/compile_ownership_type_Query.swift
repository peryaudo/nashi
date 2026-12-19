// SPDX-License-Identifier: Apache-2.0
import SwiftData
import SwiftUI
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipQueryModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_type_Query(_ r: Recorder) {
    _ = SwiftData.Query<FirstAppOwnershipQueryModel, [FirstAppOwnershipQueryModel]>.self
    r.record("compiles", true)
}
