// SPDX-License-Identifier: Apache-2.0
import SwiftData
import SwiftUI
import ProbeKit
import Foundation

@SwiftData.Model
private final class FirstAppOwnershipSortModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_Query_init(_ r: Recorder) {
    let reference = { (predicate: Foundation.Predicate<FirstAppOwnershipSortModel>) in
        SwiftData.Query<FirstAppOwnershipSortModel, [FirstAppOwnershipSortModel]>(
            filter: predicate, sort: [Foundation.SortDescriptor(\FirstAppOwnershipSortModel.value)]
        )
    }
    _ = reference
    r.record("compiles", true)
}
