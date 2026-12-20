// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import SwiftData
import ProbeKit

private func inventoryModelContext(_ values: inout EnvironmentValues, _ context: ModelContext) -> ModelContext {
    let previous: ModelContext = values.modelContext
    values.modelContext = context
    return previous
}

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_EnvironmentValues_modelContext(_ r: Recorder) {
    let reference: (inout EnvironmentValues, ModelContext) -> ModelContext = inventoryModelContext
    _ = reference
    r.record("compiles", true)
}
