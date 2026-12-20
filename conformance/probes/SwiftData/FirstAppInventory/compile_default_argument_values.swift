// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftData_FirstAppInventory_compile_default_argument_values(_ r: Recorder) {
    let rule: () -> Schema.Relationship.DeleteRule = { .nullify }
    let group: () -> ModelConfiguration.GroupContainer = { .automatic }
    let database: () -> ModelConfiguration.CloudKitDatabase = { .automatic }
    _ = rule
    _ = group
    _ = database
    r.record("compiles", true)
}
