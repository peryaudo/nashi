// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_member_Schema_init(_ r: Recorder) {
    func reference<Model: PersistentModel>(_ type: Model.Type) -> SwiftData.Schema {
        SwiftData.Schema([type], version: .init(1, 0, 0))
    }
    r.record("compiles", true)
}
