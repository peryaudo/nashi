// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_Schema_init_types(_ r: Recorder) {
    let reference: ([any PersistentModel.Type], Schema.Version) -> Schema = { types, version in
        Schema(types, version: version)
    }
    let defaulted: ([any PersistentModel.Type]) -> Schema = { types in
        Schema(types)
    }
    _ = reference
    _ = defaulted
    r.record("compiles", true)
}
