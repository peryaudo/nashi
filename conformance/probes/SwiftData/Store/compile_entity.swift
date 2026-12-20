// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit


@MainActor
func probe_SwiftData_Store_compile_entity(_ r: Recorder) {
    let check: (Schema.Entity, any SchemaProperty, any Decoder, any Encoder) throws -> Void = { entity, property, decoder, encoder in
        _ = Schema.Entity("E")
        _ = Schema.Entity("E", properties: property)
        _ = Schema.Entity("E", subentities: entity, properties: property)
        _ = try Schema.Entity(from: decoder)
        try entity.encode(to: encoder)
        var hasher = Hasher()
        entity.hash(into: &hasher)
        _ = entity == entity
        _ = entity.debugDescription
        _ = entity.name
        _ = entity.attributes
        _ = entity.attributesByName
        _ = entity.relationships
        _ = entity.relationshipsByName
        _ = entity.properties
        entity.inheritedProperties = []
        _ = entity.inheritedPropertiesByName
        entity.storedProperties = [property]
        _ = entity.storedPropertiesByName
        _ = entity.uniquenessConstraints
        entity.superentity = nil
        _ = entity.superentityName
        _ = entity.subentities
        _ = entity.indices
        _ = [property.isAttribute, property.isOptional, property.isRelationship, property.isTransient, property.isUnique]
        _ = property.name
        _ = property.originalName
        _ = property.valueType
    }
    _ = check
    r.record("compiles", true)
}
