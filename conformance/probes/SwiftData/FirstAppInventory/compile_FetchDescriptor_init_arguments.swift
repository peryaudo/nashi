// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit
import Foundation

@SwiftData.Model
private final class InventoryDescriptorModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_FetchDescriptor_init_arguments(_ r: Recorder) {
    let reference: (Predicate<InventoryDescriptorModel>?, [SortDescriptor<InventoryDescriptorModel>])
        -> FetchDescriptor<InventoryDescriptorModel> = { predicate, sortBy in
        FetchDescriptor(predicate: predicate, sortBy: sortBy)
    }
    let predicateOnly: (Predicate<InventoryDescriptorModel>?) -> FetchDescriptor<InventoryDescriptorModel> = {
        predicate in FetchDescriptor(predicate: predicate)
    }
    let defaulted: () -> FetchDescriptor<InventoryDescriptorModel> = { FetchDescriptor() }
    _ = reference
    _ = predicateOnly
    _ = defaulted
    r.record("compiles", true)
}
