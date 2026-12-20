// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@SwiftData.Model
private final class InventoryRelationshipParent {
    @SwiftData.Relationship(deleteRule: .nullify, minimumModelCount: 0,
                            maximumModelCount: 0, originalName: "old",
                            inverse: \InventoryRelationshipChild.parent, hashModifier: "1")
    var children: [InventoryRelationshipChild] = []

    init() {}
}

@SwiftData.Model
private final class InventoryRelationshipChild {
    var parent: InventoryRelationshipParent?

    init() {}
}

@MainActor
func probe_SwiftData_FirstAppInventory_compile_macro_Relationship_arguments(_ r: Recorder) {
    _ = InventoryRelationshipParent.self
    _ = InventoryRelationshipChild.self
    r.record("compiles", true)
}
