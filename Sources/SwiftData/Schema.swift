// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
internal import NashiRuntime

public final class Schema: Hashable, Codable, CustomDebugStringConvertible, @unchecked Sendable {
    public init(_ types: [any PersistentModel.Type], version: Schema.Version = Version(1, 0, 0)) {
        nashiUnimplemented("Schema.init(_:version:)")
    }

    public var debugDescription: String {
        nashiUnimplemented("Schema.debugDescription")
    }

    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("Schema.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("Schema.encode(to:)")
    }

    public static func == (lhs: Schema, rhs: Schema) -> Bool {
        nashiUnimplemented("Schema.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("Schema.hash(into:)")
    }

    public init(_ entities: Schema.Entity..., version: Schema.Version = Version(1, 0, 0)) {
        nashiUnimplemented("Schema.init(_:version:)")
    }

    public convenience init(_ types: any PersistentModel.Type..., version: Schema.Version = Version(1, 0, 0)) {
        nashiUnimplemented("Schema.init(_:version:)")
    }

    public init() {
        nashiUnimplemented("Schema.init()")
    }

    public convenience init(versionedSchema: any VersionedSchema.Type) {
        nashiUnimplemented("Schema.init(versionedSchema:)")
    }

    public var entities: [Schema.Entity] {
        nashiUnimplemented("Schema.entities")
    }

    public var entitiesByName: [String : Schema.Entity] {
        nashiUnimplemented("Schema.entitiesByName")
    }

    public var version: Schema.Version {
        nashiUnimplemented("Schema.version")
    }

    public var encodingVersion: Schema.Version {
        nashiUnimplemented("Schema.encodingVersion")
    }

    public static var schemaEncodingVersion: Schema.Version {
        nashiUnimplemented("Schema.schemaEncodingVersion")
    }

    public func entity<T>(for type: T.Type) -> Schema.Entity? where T: PersistentModel {
        nashiUnimplemented("Schema.entity(for:)")
    }

    public static func entityName<T>(for type: T.Type) -> String where T: PersistentModel {
        nashiUnimplemented("Schema.entityName(for:)")
    }

    public func save(to toURL: URL) throws {
        nashiUnimplemented("Schema.save(to:)")
    }

    public static func load(from fromURL: URL) throws -> Schema {
        nashiUnimplemented("Schema.load(from:)")
    }

    public struct Version: Hashable, Comparable, Codable, CustomStringConvertible, Sendable {
        public init(_ major: Int, _ minor: Int, _ patch: Int) {
            nashiUnimplemented("Schema.Version.init(_:_:_:)")
        }

        public var major: Int {
            nashiUnimplemented("Schema.Version.major")
        }

        public var minor: Int {
            nashiUnimplemented("Schema.Version.minor")
        }

        public var patch: Int {
            nashiUnimplemented("Schema.Version.patch")
        }

        public var description: String {
            nashiUnimplemented("Schema.Version.description")
        }

        public static func == (lhs: Schema.Version, rhs: Schema.Version) -> Bool {
            nashiUnimplemented("Schema.Version.==(_:_:)")
        }

        public static func < (lhs: Schema.Version, rhs: Schema.Version) -> Bool {
            nashiUnimplemented("Schema.Version.<(_:_:)")
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("Schema.Version.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("Schema.Version.encode(to:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("Schema.Version.hash(into:)")
        }
    }

    public class Attribute: SchemaProperty, CustomDebugStringConvertible, @unchecked Sendable {
        public var debugDescription: String {
            nashiUnimplemented("Schema.Attribute.debugDescription")
        }

        public required init(from decoder: any Decoder) throws {
            nashiUnimplemented("Schema.Attribute.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("Schema.Attribute.encode(to:)")
        }

        public static func == (lhs: Schema.Attribute, rhs: Schema.Attribute) -> Bool {
            nashiUnimplemented("Schema.Attribute.==(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("Schema.Attribute.hash(into:)")
        }

        public init(_ options: Schema.Attribute.Option..., originalName: String? = nil, hashModifier: String? = nil) {
            nashiUnimplemented("Schema.Attribute.init(_:originalName:hashModifier:)")
        }

        public init(
            name: String,
            originalName: String? = nil,
            options: [Schema.Attribute.Option] = [],
            valueType: any Any.Type,
            defaultValue: Any? = nil,
            hashModifier: String? = nil
        ) {
            nashiUnimplemented("Schema.Attribute.init(name:originalName:options:valueType:defaultValue:hashModifier:)")
        }

        public var defaultValue: Any? {
            get { nashiUnimplemented("Schema.Attribute.defaultValue") }
            set { nashiUnimplemented("Schema.Attribute.defaultValue") }
        }

        public var options: [Schema.Attribute.Option] {
            get { nashiUnimplemented("Schema.Attribute.options") }
            set { nashiUnimplemented("Schema.Attribute.options") }
        }

        public var hashModifier: String? {
            get { nashiUnimplemented("Schema.Attribute.hashModifier") }
            set { nashiUnimplemented("Schema.Attribute.hashModifier") }
        }

        public var isTransformable: Bool {
            nashiUnimplemented("Schema.Attribute.isTransformable")
        }

        public var isUnique: Bool {
            nashiUnimplemented("Schema.Attribute.isUnique")
        }

        public var name: String {
            get { nashiUnimplemented("Schema.Attribute.name") }
            set { nashiUnimplemented("Schema.Attribute.name") }
        }

        public var originalName: String {
            get { nashiUnimplemented("Schema.Attribute.originalName") }
            set { nashiUnimplemented("Schema.Attribute.originalName") }
        }

        public var valueType: any Any.Type {
            get { nashiUnimplemented("Schema.Attribute.valueType") }
            set { nashiUnimplemented("Schema.Attribute.valueType") }
        }

        public struct Option: Hashable, Codable, CustomDebugStringConvertible, Sendable {
            public static var unique: Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.unique")
            }

            public var debugDescription: String {
                nashiUnimplemented("Schema.Attribute.Option.debugDescription")
            }

            public init(from decoder: any Decoder) throws {
                nashiUnimplemented("Schema.Attribute.Option.init(from:)")
            }

            public func encode(to encoder: any Encoder) throws {
                nashiUnimplemented("Schema.Attribute.Option.encode(to:)")
            }

            public static func == (lhs: Schema.Attribute.Option, rhs: Schema.Attribute.Option) -> Bool {
                nashiUnimplemented("Schema.Attribute.Option.==(_:_:)")
            }

            public func hash(into hasher: inout Hasher) {
                nashiUnimplemented("Schema.Attribute.Option.hash(into:)")
            }

            public static var allowsCloudEncryption: Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.allowsCloudEncryption")
            }

            public static var externalStorage: Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.externalStorage")
            }

            public static var preserveValueOnDeletion: Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.preserveValueOnDeletion")
            }

            public static var spotlight: Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.spotlight")
            }

            public static var ephemeral: Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.ephemeral")
            }

            public static func transformable(by transformerType: ValueTransformer.Type) -> Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.transformable(by:)")
            }

            public static func transformable(by transformerName: String) -> Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.transformable(by:)")
            }
        }
    }

    public final class Relationship: SchemaProperty, CustomDebugStringConvertible, @unchecked Sendable {
        public var debugDescription: String {
            nashiUnimplemented("Schema.Relationship.debugDescription")
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("Schema.Relationship.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("Schema.Relationship.encode(to:)")
        }

        public static func == (lhs: Schema.Relationship, rhs: Schema.Relationship) -> Bool {
            nashiUnimplemented("Schema.Relationship.==(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("Schema.Relationship.hash(into:)")
        }

        public init(
            _ options: Schema.Relationship.Option...,
            deleteRule: Schema.Relationship.DeleteRule = .nullify,
            minimumModelCount: Int? = 0,
            maximumModelCount: Int? = 0,
            originalName: String? = nil,
            inverse: AnyKeyPath? = nil,
            hashModifier: String? = nil
        ) {
            nashiUnimplemented("Schema.Relationship.init(_:deleteRule:minimumModelCount:maximumModelCount:originalName:inverse:hashModifier:)")
        }

        public var keypath: AnyKeyPath? {
            get { nashiUnimplemented("Schema.Relationship.keypath") }
            set { nashiUnimplemented("Schema.Relationship.keypath") }
        }

        public var destination: String {
            get { nashiUnimplemented("Schema.Relationship.destination") }
            set { nashiUnimplemented("Schema.Relationship.destination") }
        }

        public var inverseName: String? {
            get { nashiUnimplemented("Schema.Relationship.inverseName") }
            set { nashiUnimplemented("Schema.Relationship.inverseName") }
        }

        public var inverseKeyPath: AnyKeyPath? {
            get { nashiUnimplemented("Schema.Relationship.inverseKeyPath") }
            set { nashiUnimplemented("Schema.Relationship.inverseKeyPath") }
        }

        public var deleteRule: Schema.Relationship.DeleteRule {
            get { nashiUnimplemented("Schema.Relationship.deleteRule") }
            set { nashiUnimplemented("Schema.Relationship.deleteRule") }
        }

        public var isToOneRelationship: Bool {
            nashiUnimplemented("Schema.Relationship.isToOneRelationship")
        }

        public var options: [Schema.Relationship.Option] {
            get { nashiUnimplemented("Schema.Relationship.options") }
            set { nashiUnimplemented("Schema.Relationship.options") }
        }

        public var hashModifier: String? {
            get { nashiUnimplemented("Schema.Relationship.hashModifier") }
            set { nashiUnimplemented("Schema.Relationship.hashModifier") }
        }

        public var maximumModelCount: Int? {
            get { nashiUnimplemented("Schema.Relationship.maximumModelCount") }
            set { nashiUnimplemented("Schema.Relationship.maximumModelCount") }
        }

        public var minimumModelCount: Int? {
            get { nashiUnimplemented("Schema.Relationship.minimumModelCount") }
            set { nashiUnimplemented("Schema.Relationship.minimumModelCount") }
        }

        public var isUnique: Bool {
            nashiUnimplemented("Schema.Relationship.isUnique")
        }

        public var name: String {
            get { nashiUnimplemented("Schema.Relationship.name") }
            set { nashiUnimplemented("Schema.Relationship.name") }
        }

        public var originalName: String {
            get { nashiUnimplemented("Schema.Relationship.originalName") }
            set { nashiUnimplemented("Schema.Relationship.originalName") }
        }

        public var valueType: any Any.Type {
            get { nashiUnimplemented("Schema.Relationship.valueType") }
            set { nashiUnimplemented("Schema.Relationship.valueType") }
        }

        public struct Option: Hashable, Codable, CustomDebugStringConvertible {
            public var debugDescription: String {
                nashiUnimplemented("Schema.Relationship.Option.debugDescription")
            }

            public init(from decoder: any Decoder) throws {
                nashiUnimplemented("Schema.Relationship.Option.init(from:)")
            }

            public func encode(to encoder: any Encoder) throws {
                nashiUnimplemented("Schema.Relationship.Option.encode(to:)")
            }

            public static func == (lhs: Schema.Relationship.Option, rhs: Schema.Relationship.Option) -> Bool {
                nashiUnimplemented("Schema.Relationship.Option.==(_:_:)")
            }

            public func hash(into hasher: inout Hasher) {
                nashiUnimplemented("Schema.Relationship.Option.hash(into:)")
            }

            public static var unique: Schema.Relationship.Option {
                nashiUnimplemented("Schema.Relationship.Option.unique")
            }
        }

        public enum DeleteRule {
            case nullify
        }
    }

    public final class Entity: Hashable, Codable, CustomDebugStringConvertible, @unchecked Sendable {
        public var debugDescription: String {
            nashiUnimplemented("Schema.Entity.debugDescription")
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("Schema.Entity.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("Schema.Entity.encode(to:)")
        }

        public static func == (lhs: Schema.Entity, rhs: Schema.Entity) -> Bool {
            nashiUnimplemented("Schema.Entity.==(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("Schema.Entity.hash(into:)")
        }

        public init(_ name: String) {
            nashiUnimplemented("Schema.Entity.init(_:)")
        }

        public init(_ name: String, properties: any SchemaProperty...) {
            nashiUnimplemented("Schema.Entity.init(_:properties:)")
        }

        public init(_ name: String, subentities: Schema.Entity..., properties: any SchemaProperty...) {
            nashiUnimplemented("Schema.Entity.init(_:subentities:properties:)")
        }

        public var name: String {
            get { nashiUnimplemented("Schema.Entity.name") }
            set { nashiUnimplemented("Schema.Entity.name") }
        }

        public var attributes: Set<Schema.Attribute> {
            get { nashiUnimplemented("Schema.Entity.attributes") }
            set { nashiUnimplemented("Schema.Entity.attributes") }
        }

        public var attributesByName: [String : Schema.Attribute] {
            get { nashiUnimplemented("Schema.Entity.attributesByName") }
            set { nashiUnimplemented("Schema.Entity.attributesByName") }
        }

        public var relationships: Set<Schema.Relationship> {
            get { nashiUnimplemented("Schema.Entity.relationships") }
            set { nashiUnimplemented("Schema.Entity.relationships") }
        }

        public var relationshipsByName: [String : Schema.Relationship] {
            get { nashiUnimplemented("Schema.Entity.relationshipsByName") }
            set { nashiUnimplemented("Schema.Entity.relationshipsByName") }
        }

        public var properties: [any SchemaProperty] {
            nashiUnimplemented("Schema.Entity.properties")
        }

        public var inheritedProperties: [any SchemaProperty] {
            get { nashiUnimplemented("Schema.Entity.inheritedProperties") }
            set { nashiUnimplemented("Schema.Entity.inheritedProperties") }
        }

        public var inheritedPropertiesByName: [String : any SchemaProperty] {
            get { nashiUnimplemented("Schema.Entity.inheritedPropertiesByName") }
            set { nashiUnimplemented("Schema.Entity.inheritedPropertiesByName") }
        }

        public var storedProperties: [any SchemaProperty] {
            get { nashiUnimplemented("Schema.Entity.storedProperties") }
            set { nashiUnimplemented("Schema.Entity.storedProperties") }
        }

        public var storedPropertiesByName: [String : any SchemaProperty] {
            get { nashiUnimplemented("Schema.Entity.storedPropertiesByName") }
            set { nashiUnimplemented("Schema.Entity.storedPropertiesByName") }
        }

        public var uniquenessConstraints: [[String]] {
            get { nashiUnimplemented("Schema.Entity.uniquenessConstraints") }
            set { nashiUnimplemented("Schema.Entity.uniquenessConstraints") }
        }

        public var superentity: Schema.Entity? {
            get { nashiUnimplemented("Schema.Entity.superentity") }
            set { nashiUnimplemented("Schema.Entity.superentity") }
        }

        public var superentityName: String? {
            get { nashiUnimplemented("Schema.Entity.superentityName") }
            set { nashiUnimplemented("Schema.Entity.superentityName") }
        }

        public var subentities: Set<Schema.Entity> {
            get { nashiUnimplemented("Schema.Entity.subentities") }
            set { nashiUnimplemented("Schema.Entity.subentities") }
        }

        public var indices: [[String]] {
            get { nashiUnimplemented("Schema.Entity.indices") }
            set { nashiUnimplemented("Schema.Entity.indices") }
        }
    }

    public struct PropertyMetadata {
        public init(
            name: String,
            keypath: AnyKeyPath,
            defaultValue: Any? = nil,
            metadata: (any SchemaProperty)? = nil
        ) {
            nashiUnimplemented("Schema.PropertyMetadata.init(name:keypath:defaultValue:metadata:)")
        }
    }
}

public protocol SchemaProperty: Decodable, Encodable, Hashable {
    var isAttribute: Bool { get }
    var isOptional: Bool { get }
    var isRelationship: Bool { get }
    var isTransient: Bool { get }
    var isUnique: Bool { get }
    var name: String { get set }
    var originalName: String { get set }
    var valueType: any Any.Type { get set }
}

extension SchemaProperty {
    public var isAttribute: Bool {
        nashiUnimplemented("SchemaProperty.isAttribute")
    }

    public var isOptional: Bool {
        nashiUnimplemented("SchemaProperty.isOptional")
    }

    public var isRelationship: Bool {
        nashiUnimplemented("SchemaProperty.isRelationship")
    }

    public var isTransient: Bool {
        nashiUnimplemented("SchemaProperty.isTransient")
    }
}

public protocol VersionedSchema: SendableMetatype {
    static var versionIdentifier: Schema.Version { get }
    static var models: [any PersistentModel.Type] { get }
}

public protocol SchemaMigrationPlan: SendableMetatype {}
