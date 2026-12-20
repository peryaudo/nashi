// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit
import Foundation
import SwiftUI

@SwiftData.Model
private final class InventoryTransactionQueryModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_Query_init_transaction(_ r: Recorder) {
    let reference: @MainActor (Predicate<InventoryTransactionQueryModel>?,
                              [SortDescriptor<InventoryTransactionQueryModel>], Transaction?)
        -> SwiftData.Query<InventoryTransactionQueryModel, [InventoryTransactionQueryModel]> = {
        filter, sort, transaction in
        SwiftData.Query(filter: filter, sort: sort, transaction: transaction)
    }
    let defaulted: @MainActor (Predicate<InventoryTransactionQueryModel>?,
                              [SortDescriptor<InventoryTransactionQueryModel>])
        -> SwiftData.Query<InventoryTransactionQueryModel, [InventoryTransactionQueryModel]> = {
        filter, sort in
        SwiftData.Query(filter: filter, sort: sort)
    }
    _ = reference
    _ = defaulted
    r.record("compiles", true)
}
