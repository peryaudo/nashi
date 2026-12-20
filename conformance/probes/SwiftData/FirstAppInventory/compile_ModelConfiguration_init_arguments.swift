// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelConfiguration_init_arguments(_ r: Recorder) {
    let reference: (String?, Schema?, Bool, Bool, ModelConfiguration.GroupContainer,
                    ModelConfiguration.CloudKitDatabase) -> ModelConfiguration = {
        name, schema, inMemory, allowsSave, group, database in
        ModelConfiguration(name, schema: schema, isStoredInMemoryOnly: inMemory,
                           allowsSave: allowsSave, groupContainer: group, cloudKitDatabase: database)
    }
    _ = reference
    r.record("compiles", true)
}
