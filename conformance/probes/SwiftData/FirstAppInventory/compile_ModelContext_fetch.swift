// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class InventoryFetchModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContext_fetch(_ r: Recorder) {
    let reference: (ModelContext, FetchDescriptor<InventoryFetchModel>) throws -> [InventoryFetchModel] = {
        context, descriptor in
        try context.fetch(descriptor)
    }
    _ = reference
    r.record("compiles", true)
}
