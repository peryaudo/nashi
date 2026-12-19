// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_transaction(_ r: Recorder) {
    let reference = { (context: SwiftData.ModelContext) throws in try context.transaction {} }
    _ = reference
    r.record("compiles", true)
}
