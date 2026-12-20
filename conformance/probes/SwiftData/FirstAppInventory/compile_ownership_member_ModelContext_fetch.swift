// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class FirstAppOwnershipFetchEntity {
    var value: Int = 0

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_ModelContext_fetch(_ r: Recorder) {
    let reference = { (context: SwiftData.ModelContext, descriptor: SwiftData.FetchDescriptor<FirstAppOwnershipFetchEntity>) in
        try context.fetch(descriptor)
    }
    _ = reference
    r.record("compiles", true)
}
