// SPDX-License-Identifier: Apache-2.0
import SwiftData
import ProbeKit

@Model
private final class Parent {
    var name: String = "parent"
    @Relationship(originalName: "oldChildren", inverse: \Child.parent) var children: [Child] = []
    init() {}
}

@Model
private final class Child {
    var parent: Parent?
    var note: String = "child"
    init() {}
}

@MainActor
func probe_SwiftData_Store_entity_relationship_original_names(_ r: Recorder) {
    let schema = Schema([Parent.self, Child.self])
    for entity in schema.entities.sorted(by: { $0.name < $1.name }) {
        for relationship in entity.relationships.sorted(by: { $0.name < $1.name }) {
            let key = entity.name + "." + relationship.name
            r.record(key + ".originalName", relationship.originalName)
            r.record(key + ".inverseName", relationship.inverseName)
        }
    }
}
