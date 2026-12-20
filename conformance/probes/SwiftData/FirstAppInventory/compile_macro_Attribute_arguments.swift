// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class InventoryAttributeModel {
    @SwiftData.Attribute(.unique, originalName: "old", hashModifier: "1")
    var value: String = ""

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_macro_Attribute_arguments(_ r: Recorder) {
    _ = InventoryAttributeModel.self
    r.record("compiles", true)
}
