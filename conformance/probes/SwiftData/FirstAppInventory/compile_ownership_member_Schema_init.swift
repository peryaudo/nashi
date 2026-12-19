// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipSchemaModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_Schema_init(_ r: Recorder) {
    let reference = { SwiftData.Schema([FirstAppOwnershipSchemaModel.self], version: .init(1, 0, 0)) }
    _ = reference
    r.record("compiles", true)
}
