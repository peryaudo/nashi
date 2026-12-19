// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit
import Foundation

@SwiftData.Model
private final class FirstAppOwnershipPredicateModel {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_FetchDescriptor_init(_ r: Recorder) {
    let reference = { (predicate: Foundation.Predicate<FirstAppOwnershipPredicateModel>) in
        SwiftData.FetchDescriptor<FirstAppOwnershipPredicateModel>(predicate: predicate)
    }
    _ = reference
    r.record("compiles", true)
}
