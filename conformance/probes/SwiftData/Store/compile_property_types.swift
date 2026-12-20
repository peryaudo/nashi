// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit


@MainActor
func probe_SwiftData_Store_compile_property_types(_ r: Recorder) {
    let check: (Schema.Attribute, Schema.Relationship, Schema.Attribute.Option, Schema.Relationship.Option, any Decoder, any Encoder) throws -> Void = { attribute, relationship, a, b, decoder, encoder in
        _ = Schema.Attribute(.unique)
        _ = Schema.Attribute(name: "value", valueType: Int.self)
        _ = Schema.Relationship(.unique, deleteRule: .nullify)
        _ = try Schema.Attribute(from: decoder)
        _ = try Schema.Relationship(from: decoder)
        _ = try Schema.Attribute.Option(from: decoder)
        _ = try Schema.Relationship.Option(from: decoder)
        try attribute.encode(to: encoder)
        try relationship.encode(to: encoder)
        try a.encode(to: encoder)
        try b.encode(to: encoder)
        var hasher = Hasher()
        attribute.hash(into: &hasher)
        relationship.hash(into: &hasher)
        a.hash(into: &hasher)
        b.hash(into: &hasher)
        _ = attribute == attribute
        _ = relationship == relationship
        _ = a == a
        _ = b == b
        _ = [attribute.debugDescription, relationship.debugDescription, a.debugDescription, b.debugDescription]
        _ = attribute.defaultValue
        _ = attribute.options
        _ = attribute.hashModifier
        _ = attribute.isTransformable
        _ = attribute.isUnique
        _ = attribute.name
        _ = attribute.originalName
        _ = attribute.valueType
        _ = relationship.keypath
        _ = relationship.destination
        _ = relationship.inverseName
        _ = relationship.inverseKeyPath
        _ = relationship.deleteRule
        _ = relationship.isToOneRelationship
        _ = relationship.options
        _ = relationship.hashModifier
        _ = relationship.maximumModelCount
        _ = relationship.minimumModelCount
        _ = relationship.isUnique
        _ = relationship.name
        _ = relationship.originalName
        _ = relationship.valueType
        _ = [Schema.Attribute.Option.allowsCloudEncryption, .externalStorage, .preserveValueOnDeletion, .spotlight, .ephemeral, .transformable(by: "name"), .transformable(by: ValueTransformer.self)]
        _ = Schema.PropertyMetadata(name: "value", keypath: \String.count)
    }
    _ = check
    r.record("compiles", true)
}
