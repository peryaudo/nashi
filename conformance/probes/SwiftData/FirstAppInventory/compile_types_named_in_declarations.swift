// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_types_named_in_declarations(_ r: Recorder) {
    _ = Schema.Attribute.self
    _ = Schema.Attribute.Option.self
    _ = Schema.Relationship.self
    _ = Schema.Relationship.Option.self
    _ = Schema.Relationship.DeleteRule.self
    _ = ModelConfiguration.GroupContainer.self
    _ = ModelConfiguration.CloudKitDatabase.self
    _ = (any SchemaMigrationPlan).self
    _ = (any DataStoreConfiguration).self
    r.record("compiles", true)
}
