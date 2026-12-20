// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_DataStoreConfiguration_name(_ r: Recorder) {
    func reference<C: DataStoreConfiguration>(_ configuration: C) -> String {
        let name: String = configuration.name
        return name
    }
    r.record("compiles", true)
}
