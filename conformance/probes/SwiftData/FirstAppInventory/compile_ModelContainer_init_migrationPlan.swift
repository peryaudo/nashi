// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_ModelContainer_init_migrationPlan(_ r: Recorder) {
    let reference: (Schema, (any SchemaMigrationPlan.Type)?, [ModelConfiguration])
        throws -> ModelContainer = { schema, migrationPlan, configurations in
        try ModelContainer(for: schema, migrationPlan: migrationPlan, configurations: configurations)
    }
    _ = reference
    r.record("compiles", true)
}
