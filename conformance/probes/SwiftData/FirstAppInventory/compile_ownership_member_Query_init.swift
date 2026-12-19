// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit
import Foundation

@SwiftData.Model
private final class FirstAppOwnershipSortModel { var value: Int = 0 }

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_Query_init(_ r: Recorder) {
    let reference = { (predicate: Foundation.Predicate<FirstAppOwnershipSortModel>) in
        SwiftData.Query(filter: predicate, sort: [Foundation.SortDescriptor(\FirstAppOwnershipSortModel.value)])
    }
    _ = reference
    r.record("compiles", true)
}
