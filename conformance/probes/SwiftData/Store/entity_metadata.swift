// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Shelf {
    var title: String
    @Relationship(inverse: \Volume.shelf) var volumes: [Volume] = []
    init(_ title: String) { self.title = title }
}

@Model
private final class Volume {
    @Attribute(.unique) var code: Int
    var note: String?
    @Transient var draft: String = ""
    var shelf: Shelf?
    init(_ code: Int) { self.code = code }
}

@MainActor
func probe_SwiftData_Store_entity_metadata(_ r: Recorder) {
    let schema = Schema([Shelf.self, Volume.self])
    for entity in schema.entities.sorted(by: { $0.name < $1.name }) {
        r.record(entity.name + ".attributes", entity.attributes.map { $0.name }.sorted())
        r.record(entity.name + ".relationships", entity.relationships.map { $0.name }.sorted())
        r.record(entity.name + ".stored", entity.storedProperties.map { $0.name }.sorted())
        r.record(entity.name + ".unique", entity.uniquenessConstraints.map { $0.sorted().joined(separator: ",") }.sorted())
        for property in entity.storedProperties {
            r.record(entity.name + "." + property.name, [property.isOptional, property.isUnique, property.isTransient, property.isAttribute, property.isRelationship])
        }
        for relationship in entity.relationships {
            r.record(entity.name + "." + relationship.name + ".destination", relationship.destination)
            r.record(entity.name + "." + relationship.name + ".inverse", relationship.inverseName)
            r.record(entity.name + "." + relationship.name + ".toOne", relationship.isToOneRelationship)
            r.record(entity.name + "." + relationship.name + ".minimum", relationship.minimumModelCount)
            r.record(entity.name + "." + relationship.name + ".maximum", relationship.maximumModelCount)
        }
    }
}
