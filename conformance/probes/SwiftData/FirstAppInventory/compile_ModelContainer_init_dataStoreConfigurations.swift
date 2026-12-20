// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContainer_init_dataStoreConfigurations(_ r: Recorder) {
    let reference: (Schema, [any DataStoreConfiguration]) throws -> ModelContainer = {
        schema, configurations in
        try ModelContainer(for: schema, configurations: configurations)
    }
    _ = reference
    r.record("compiles", true)
}
