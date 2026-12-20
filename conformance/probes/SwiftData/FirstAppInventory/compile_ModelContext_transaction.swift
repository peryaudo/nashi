// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContext_transaction(_ r: Recorder) {
    let reference: (ModelContext) throws -> Void = { context in
        let block: () throws -> Void = {}
        try context.transaction(block: block)
        try context.transaction {}
    }
    _ = reference
    r.record("compiles", true)
}
