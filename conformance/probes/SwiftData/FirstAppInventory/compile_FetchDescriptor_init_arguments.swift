// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit
import Foundation

@MainActor
func probe_SwiftData_FirstAppInventory_compile_FetchDescriptor_init_arguments(_ r: Recorder) {
    func references<Model: PersistentModel>(_ type: Model.Type) {
        let reference: (Predicate<Model>?, [SortDescriptor<Model>]) -> FetchDescriptor<Model> = {
            predicate, sortBy in FetchDescriptor(predicate: predicate, sortBy: sortBy)
        }
        let predicateOnly: (Predicate<Model>?) -> FetchDescriptor<Model> = {
            predicate in FetchDescriptor(predicate: predicate)
        }
        let defaulted: () -> FetchDescriptor<Model> = { FetchDescriptor() }
        _ = reference
        _ = predicateOnly
        _ = defaulted
    }
    r.record("compiles", true)
}
