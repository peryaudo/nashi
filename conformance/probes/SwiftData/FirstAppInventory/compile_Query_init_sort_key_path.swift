// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

@SwiftData.Model
private final class InventoryKeyPathQueryModel {
    var name: String = ""

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_Query_init_sort_key_path(_ r: Recorder) {
    let reference: @MainActor () -> SwiftData.Query<InventoryKeyPathQueryModel, [InventoryKeyPathQueryModel]> = {
        SwiftData.Query(
            filter: #Predicate<InventoryKeyPathQueryModel> { $0.name == "Japan" },
            sort: \InventoryKeyPathQueryModel.name
        )
    }
    let explicit: @MainActor (Predicate<InventoryKeyPathQueryModel>?, KeyPath<InventoryKeyPathQueryModel, String>, SortOrder, Transaction?)
        -> SwiftData.Query<InventoryKeyPathQueryModel, [InventoryKeyPathQueryModel]> = { filter, sort, order, transaction in
        SwiftData.Query(filter: filter, sort: sort, order: order, transaction: transaction)
    }
    _ = reference
    _ = explicit
    r.record("compiles", true)
}
