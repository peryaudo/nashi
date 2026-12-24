// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
internal import NashiRuntime

public final class Schema: Hashable, Codable, CustomDebugStringConvertible, @unchecked Sendable {
    public init(_ types: [any PersistentModel.Type], version: Schema.Version = Version(1, 0, 0)) {
        self.version = version
        var queue = types
        var visited = Set<ObjectIdentifier>()
        while let type = queue.first {
            queue.removeFirst()
            guard visited.insert(ObjectIdentifier(type)).inserted else { continue }
            let entity = Entity(String(describing: type))
            modelTypes[entity.name] = type
            entity.propertyOrder = type.schemaMetadata.map(\.name)
            for item in type.schemaMetadata {
                let valueType = Swift.type(of: item.keypath).valueType
                if let target = destination(valueType) {
                    queue.append(target)
                    let property = item.metadata as? Relationship ?? Relationship()
                    property.name = item.name
                    property.keypath = item.keypath
                    property.valueType = valueType
                    property.destination = String(describing: target)
                    if property.isToOneRelationship { property.minimumModelCount = nil; property.maximumModelCount = nil }
                    entity.relationships.insert(property)
                } else {
                    let property = item.metadata as? Attribute ?? Attribute()
                    property.name = item.name
                    property.valueType = valueType
                    property.defaultValue = item.defaultValue
                    entity.attributes.insert(property)
                }
            }
            entities.append(entity)
        }
        for entity in entities {
            for relation in entity.relationships {
                guard let key = relation.keypath,
                      let owner = Swift.type(of: key).rootType as? any PersistentModel.Type,
                      let target = destination(Swift.type(of: key).valueType) else { continue }
                relation.inverseName = inverseProperty(for: key, owner: owner, target: target)?.name
            }
        }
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
        lhs.version == rhs.version && lhs.entities == rhs.entities
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(version)
        hasher.combine(entities)
    }

    public init(_ entities: Schema.Entity..., version: Schema.Version = Version(1, 0, 0)) { nashiUnimplemented("Schema.init(_:version:)") }

    public convenience init(_ types: any PersistentModel.Type..., version: Schema.Version = Version(1, 0, 0)) { self.init(types, version: version) }

    public init() {
        self.version = Version(1, 0, 0)
    }

    public convenience init(versionedSchema: any VersionedSchema.Type) {
        self.init(versionedSchema.models, version: versionedSchema.versionIdentifier)
    }

    internal var modelTypes: [String: any PersistentModel.Type] = [:]

    public private(set) var entities: [Schema.Entity] = []

    public var entitiesByName: [String : Schema.Entity] {
        Dictionary(uniqueKeysWithValues: entities.map { ($0.name, $0) })
    }

    public private(set) var version: Schema.Version = Version(1, 0, 0)

    public var encodingVersion: Schema.Version {
        nashiUnimplemented("Schema.encodingVersion")
    }

    public static var schemaEncodingVersion: Schema.Version {
        nashiUnimplemented("Schema.schemaEncodingVersion")
    }

    public func entity<T>(for type: T.Type) -> Schema.Entity? where T: PersistentModel {
        entitiesByName[Self.entityName(for: type)]
    }

    public static func entityName<T>(for type: T.Type) -> String where T: PersistentModel {
        String(describing: type)
    }

    public func save(to toURL: URL) throws {
        nashiUnimplemented("Schema.save(to:)")
    }

    public static func load(from fromURL: URL) throws -> Schema {
        nashiUnimplemented("Schema.load(from:)")
    }

    public struct Version: Hashable, Comparable, Codable, CustomStringConvertible, Sendable {
        public init(_ major: Int, _ minor: Int, _ patch: Int) {
            precondition(major >= 0 && minor >= 0 && patch >= 0)
            self.major = major
            self.minor = minor
            self.patch = patch
        }

        public private(set) var major: Int = 0

        public private(set) var minor: Int = 0

        public private(set) var patch: Int = 0

        public var description: String {
            "\(major).\(minor).\(patch)"
        }

        public static func == (lhs: Schema.Version, rhs: Schema.Version) -> Bool {
            lhs.major == rhs.major && lhs.minor == rhs.minor && lhs.patch == rhs.patch
        }

        public static func < (lhs: Schema.Version, rhs: Schema.Version) -> Bool {
            (lhs.major, lhs.minor, lhs.patch) < (rhs.major, rhs.minor, rhs.patch)
        }

        public init(from decoder: any Decoder) throws {
            nashiUnimplemented("Schema.Version.init(from:)")
        }

        public func encode(to encoder: any Encoder) throws {
            nashiUnimplemented("Schema.Version.encode(to:)")
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(major)
            hasher.combine(minor)
            hasher.combine(patch)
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
            lhs.name == rhs.name && lhs.valueType == rhs.valueType && lhs.options == rhs.options
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(name)
            hasher.combine(ObjectIdentifier(valueType))
            hasher.combine(options)
        }

        public init(_ options: Schema.Attribute.Option..., originalName: String? = nil, hashModifier: String? = nil) {
            self.options = options
            self.suppliedOriginalName = originalName
            self.hashModifier = hashModifier
        }

        public init(
            name: String,
            originalName: String? = nil,
            options: [Schema.Attribute.Option] = [],
            valueType: any Any.Type,
            defaultValue: Any? = nil,
            hashModifier: String? = nil
        ) {
            self.name = name
            self.suppliedOriginalName = originalName
            self.options = options
            self.valueType = valueType
            self.defaultValue = defaultValue
            self.hashModifier = hashModifier
        }

        private var storedDefault: Any?
        private var hasStoredDefault = false
        public var defaultValue: Any? {
            get {
                guard hasStoredDefault else { nashiUnimplemented("Schema.Attribute.defaultValue") }
                return storedDefault
            }
            set {
                storedDefault = newValue
                hasStoredDefault = true
            }
        }

        public var options: [Schema.Attribute.Option] = []

        public var hashModifier: String? = nil

        public var isTransformable: Bool {
            nashiUnimplemented("Schema.Attribute.isTransformable")
        }

        public var isUnique: Bool {
            options.contains(.unique)
        }

        public var name: String = ""

        private var suppliedOriginalName: String?
        public var originalName: String {
            get {
                suppliedOriginalName ?? ""
            }
            set { suppliedOriginalName = newValue }
        }

        public var valueType: any Any.Type = Any.self

        public struct Option: Hashable, Codable, CustomDebugStringConvertible, Sendable {
            private let kind: String
            private init(_ kind: String) { self.kind = kind }
            public static var unique: Schema.Attribute.Option {
                Self("unique")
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
                lhs.kind == rhs.kind
            }

            public func hash(into hasher: inout Hasher) {
                hasher.combine(kind)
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
            lhs.name == rhs.name && lhs.destination == rhs.destination
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(name)
            hasher.combine(destination)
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
            self.options = options
            self.deleteRule = deleteRule
            self.minimumModelCount = minimumModelCount
            self.maximumModelCount = maximumModelCount
            self.suppliedOriginalName = originalName
            self.inverseKeyPath = inverse
            self.hashModifier = hashModifier
        }

        public var keypath: AnyKeyPath? = nil

        public var destination: String = ""

        public var inverseName: String? = nil

        public var inverseKeyPath: AnyKeyPath? = nil

        public var deleteRule: Schema.Relationship.DeleteRule = .nullify

        public var isToOneRelationship: Bool {
            (valueType as? any ModelReference.Type)?.multiple != true
        }

        public var options: [Schema.Relationship.Option] = []

        public var hashModifier: String? = nil

        public var maximumModelCount: Int? = 0

        public var minimumModelCount: Int? = 0

        public var isUnique: Bool {
            // Relationships without options report false (docs/spec/SwiftData/Store.md, U3).
            false
        }

        public var name: String = ""

        private var suppliedOriginalName: String?
        public var originalName: String {
            get {
                suppliedOriginalName ?? name
            }
            set { suppliedOriginalName = newValue }
        }

        public var valueType: any Any.Type = Any.self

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
            case cascade
            case deny
            case noAction
        }
    }

    public final class Entity: Hashable, Codable, CustomDebugStringConvertible, @unchecked Sendable {
        internal var propertyOrder: [String] = []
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
            lhs.name == rhs.name && lhs.attributes == rhs.attributes && lhs.relationships == rhs.relationships
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(name)
        }

        public init(_ name: String) {
            self.name = name
        }

        public init(_ name: String, properties: any SchemaProperty...) {
            nashiUnimplemented("Schema.Entity.init(_:properties:)")
        }

        public init(_ name: String, subentities: Schema.Entity..., properties: any SchemaProperty...) {
            nashiUnimplemented("Schema.Entity.init(_:subentities:properties:)")
        }

        public var name: String = ""

        public var attributes: Set<Schema.Attribute> = []

        public var attributesByName: [String : Schema.Attribute] {
            get { Dictionary(uniqueKeysWithValues: attributes.map { ($0.name, $0) }) }
            set { nashiUnimplemented("Schema.Entity.attributesByName") }
        }

        public var relationships: Set<Schema.Relationship> = []

        public var relationshipsByName: [String : Schema.Relationship] {
            get { Dictionary(uniqueKeysWithValues: relationships.map { ($0.name, $0) }) }
            set { nashiUnimplemented("Schema.Entity.relationshipsByName") }
        }

        public var properties: [any SchemaProperty] {
            storedProperties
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
            get {
                let byName: [String: any SchemaProperty] = Dictionary(uniqueKeysWithValues:
                    attributes.map { ($0.name, $0 as any SchemaProperty) } +
                    relationships.map { ($0.name, $0 as any SchemaProperty) })
                let ordered = propertyOrder.compactMap { byName[$0] }
                return ordered + byName.keys.filter { !propertyOrder.contains($0) }.sorted().compactMap { byName[$0] }
            }
            set { nashiUnimplemented("Schema.Entity.storedProperties") }
        }

        public var storedPropertiesByName: [String : any SchemaProperty] {
            get { nashiUnimplemented("Schema.Entity.storedPropertiesByName") }
            set { nashiUnimplemented("Schema.Entity.storedPropertiesByName") }
        }

        public var uniquenessConstraints: [[String]] {
            get { attributes.filter(\.isUnique).map { [$0.name] } }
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
        internal let name: String
        internal let keypath: AnyKeyPath
        internal let metadata: (any SchemaProperty)?
        internal let defaultValue: Any?
        public init(
            name: String,
            keypath: AnyKeyPath,
            defaultValue: Any? = nil,
            metadata: (any SchemaProperty)? = nil
        ) {
            self.name = name
            self.keypath = keypath
            self.defaultValue = defaultValue
            self.metadata = metadata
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
        self is Schema.Attribute
    }

    public var isOptional: Bool {
        valueType is any OptionalType.Type
    }

    public var isRelationship: Bool {
        // Even relationship metadata reports false (docs/spec/SwiftData/Store.md, U3).
        false
    }

    public var isTransient: Bool {
        // Transients are excluded from stored metadata (docs/spec/SwiftData/Store.md, U3).
        false
    }
}

public protocol VersionedSchema: SendableMetatype {
    static var versionIdentifier: Schema.Version { get }
    static var models: [any PersistentModel.Type] { get }
}

public protocol SchemaMigrationPlan: SendableMetatype {}

internal protocol OptionalType {}
extension Optional: OptionalType {}
