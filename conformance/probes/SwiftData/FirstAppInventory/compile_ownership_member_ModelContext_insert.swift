// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipInsertEntity {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelContext_insert(_ r: Recorder) {
    let reference = { (context: SwiftData.ModelContext, entity: FirstAppOwnershipInsertEntity) in
        context.insert(entity)
    }
    _ = reference
    r.record("compiles", true)
}
