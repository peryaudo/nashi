// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ownership_type_FetchDescriptor(_ r: Recorder) {
    func reference<Model: PersistentModel>(_ type: Model.Type) {
        _ = SwiftData.FetchDescriptor<Model>.self
    }
    r.record("compiles", true)
}
