// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class InventoryInsertModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContext_insert(_ r: Recorder) {
    let reference: (ModelContext, InventoryInsertModel) -> Void = { context, model in
        context.insert(model)
    }
    _ = reference
    r.record("compiles", true)
}
