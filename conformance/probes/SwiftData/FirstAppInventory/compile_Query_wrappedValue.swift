// SPDX-License-Identifier: Apache-2.0
import SwiftData
import SwiftUI
import ProbeKit

@SwiftData.Model
private final class InventoryWrappedQueryModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_Query_wrappedValue(_ r: Recorder) {
    let reference: @MainActor (SwiftData.Query<InventoryWrappedQueryModel, [InventoryWrappedQueryModel]>)
        -> [InventoryWrappedQueryModel] = { query in
        query.wrappedValue
    }
    _ = reference
    r.record("compiles", true)
}
