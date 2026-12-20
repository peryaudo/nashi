// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
internal import NashiRuntime

public protocol PersistentModel: AnyObject, Observable, Hashable, Identifiable, SendableMetatype {
    associatedtype Root: PersistentModel = Self
    init(backingData: any BackingData<Self>)
    static var schemaMetadata: [Schema.PropertyMetadata] { get }
    var persistentBackingData: any BackingData<Self> { get set }
}

extension PersistentModel {
    public static func createBackingData() -> some BackingData<Self> {
        MemoryBacking<Self>(for: Self.self)
    }

    internal static func instantiateRecord(_ record: MemoryRecord) -> any PersistentModel {
        let backing = MemoryBacking<Self>(for: Self.self)
        backing.identifier = record.identifier
        backing.values = record.values
        return Self(backingData: backing)
    }

    internal var memory: MemoryState {
        guard let state = persistentBackingData as? MemoryState else {
            nashiUnimplemented("PersistentModel.persistentBackingData")
        }
        state.prepareInitialRelationships()
        return state
    }

    public var id: PersistentIdentifier {
        persistentModelID
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs === rhs
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(memory.identifier.token)
    }

    public var persistentModelID: PersistentIdentifier {
        memory.identifier
    }

    public var modelContext: ModelContext? {
        memory.context
    }

    public var hasChanges: Bool {
        memory.dirty || memory.deleted
    }

    public var isDeleted: Bool {
        memory.deleted
    }

    public func getTransformableValue<Value>(forKey: KeyPath<Self, Value>) -> Value {
        memory.read(forKey)
    }

    public func setTransformableValue<Value>(forKey: KeyPath<Self, Value>, to newValue: Value) {
        memory.write(forKey, newValue, owner: self)
    }

    public func getValue<Value, OtherModel>(
        forKey: KeyPath<Self, Value>
    ) -> Value where Value: Decodable, Value: RelationshipCollection, OtherModel == Value.PersistentElement {
        getTransformableValue(forKey: forKey)
    }

    public func getValue<Value>(forKey: KeyPath<Self, Value>) -> Value where Value: Decodable {
        getTransformableValue(forKey: forKey)
    }

    public func getValue<Value>(forKey: KeyPath<Self, Value>) -> Value where Value: PersistentModel {
        getTransformableValue(forKey: forKey)
    }

    public func getValue<Value, OtherModel>(
        forKey: KeyPath<Self, Value>
    ) -> Value where Value: RelationshipCollection, OtherModel == Value.PersistentElement {
        getTransformableValue(forKey: forKey)
    }

    public func getValue<Value>(forKey: KeyPath<Self, Value?>) -> Value? where Value: PersistentModel {
        getTransformableValue(forKey: forKey)
    }

    public func setValue<Value, OtherModel>(
        forKey: KeyPath<Self, Value>,
        to newValue: Value
    ) where Value: Encodable, Value: RelationshipCollection, OtherModel == Value.PersistentElement {
        setTransformableValue(forKey: forKey, to: newValue)
    }

    public func setValue<Value, OtherModel>(
        forKey: KeyPath<Self, Value>,
        to newValue: Value
    ) where Value: RelationshipCollection, OtherModel == Value.PersistentElement {
        setTransformableValue(forKey: forKey, to: newValue)
    }

    public func setValue<Value>(forKey: KeyPath<Self, Value?>, to newValue: Value?) where Value: PersistentModel {
        setTransformableValue(forKey: forKey, to: newValue)
    }

    public func setValue<Value>(forKey: KeyPath<Self, Value>, to newValue: Value) where Value: PersistentModel {
        setTransformableValue(forKey: forKey, to: newValue)
    }

    public func setValue<Value>(forKey: KeyPath<Self, Value>, to newValue: Value) where Value: Encodable {
        setTransformableValue(forKey: forKey, to: newValue)
    }
}

public protocol BackingData<Model> {
    associatedtype Model: PersistentModel
    init(for modelType: Self.Model.Type)
    var metadata: Any { get }
    var persistentModelID: PersistentIdentifier? { get set }
    func getTransformableValue<Value>(forKey: KeyPath<Self.Model, Value>) -> Value
    func setTransformableValue<Value>(forKey: KeyPath<Self.Model, Value>, to newValue: Value)
    func getValue<Value>(forKey: KeyPath<Self.Model, Value>) -> Value where Value: PersistentModel
    func getValue<Value, OtherModel>(forKey: KeyPath<Self.Model, Value>) -> Value where Value: RelationshipCollection, OtherModel == Value.PersistentElement
    func getValue<Value>(forKey: KeyPath<Self.Model, Value>) -> Value where Value: Decodable
    func getValue<Value>(forKey: KeyPath<Self.Model, Value?>) -> Value? where Value: PersistentModel
    func getValue<Value, OtherModel>(forKey: KeyPath<Self.Model, Value>) -> Value where Value: Decodable, Value: RelationshipCollection, OtherModel == Value.PersistentElement
    func setValue<Value>(forKey: KeyPath<Self.Model, Value>, to newValue: Value) where Value: Encodable
    func setValue<Value, OtherModel>(forKey: KeyPath<Self.Model, Value>, to newValue: Value) where Value: Encodable, Value: RelationshipCollection, OtherModel == Value.PersistentElement
    func setValue<Value>(forKey: KeyPath<Self.Model, Value>, to newValue: Value) where Value: PersistentModel
    func setValue<Value, OtherModel>(forKey: KeyPath<Self.Model, Value>, to newValue: Value) where Value: RelationshipCollection, OtherModel == Value.PersistentElement
    func setValue<Value>(forKey: KeyPath<Self.Model, Value?>, to newValue: Value?) where Value: PersistentModel
}

public protocol RelationshipCollection {
    associatedtype PersistentElement: PersistentModel
}

extension Array: RelationshipCollection where Element: PersistentModel {
    public typealias PersistentElement = Element
}

extension Optional: RelationshipCollection where Wrapped: Sequence, Wrapped.Element: PersistentModel {
    public typealias PersistentElement = Wrapped.Element
}

public struct PersistentIdentifier: Hashable, Comparable, Codable, Identifiable, Sendable {
    internal let token: UUID
    public let storeIdentifier: String?
    public let entityName: String
    internal let savedOrder: UInt64?
    private let primaryKey: String?
    private let typedPrimaryKey: IdentifierKeyValue?

    internal init(token: UUID = UUID(), storeIdentifier: String? = nil, entityName: String,
                  savedOrder: UInt64? = nil) {
        self.init(token: token, storeIdentifier: storeIdentifier, entityName: entityName,
                  savedOrder: savedOrder, primaryKey: nil, typedPrimaryKey: nil)
    }

    private init(token: UUID = UUID(), storeIdentifier: String?, entityName: String,
                 savedOrder: UInt64?, primaryKey: String?, typedPrimaryKey: IdentifierKeyValue?) {
        self.token = token
        self.storeIdentifier = storeIdentifier
        self.entityName = entityName
        self.savedOrder = savedOrder
        self.primaryKey = primaryKey
        self.typedPrimaryKey = typedPrimaryKey
    }

    public var id: ID { ID(identifier: self) }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        guard lhs.storeIdentifier == rhs.storeIdentifier, lhs.entityName == rhs.entityName else { return false }
        if lhs.primaryKey != nil || rhs.primaryKey != nil {
            return lhs.primaryKey == rhs.primaryKey
        }
        return lhs.token == rhs.token
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(storeIdentifier)
        hasher.combine(entityName)
        if let primaryKey { hasher.combine(primaryKey) }
        else { hasher.combine(token) }
    }

    public static func < (lhs: Self, rhs: Self) -> Bool {
        if lhs == rhs { return false }
        guard let leftStore = lhs.storeIdentifier else {
            return rhs.storeIdentifier != nil || lhs.token.uuidString < rhs.token.uuidString
        }
        guard let rightStore = rhs.storeIdentifier else { return false }
        if leftStore != rightStore { return leftStore < rightStore }
        if lhs.entityName != rhs.entityName { return lhs.entityName < rhs.entityName }
        if let left = lhs.primaryKey, let right = rhs.primaryKey { return left < right }
        if let left = lhs.savedOrder, let right = rhs.savedOrder { return left < right }
        nashiUnimplemented("PersistentIdentifier.<(_:_:)")
    }

    private struct Representation: Codable {
        let implementation: Implementation

        struct Implementation: Codable {
            let entityName: String
            let isTemporary: Bool
            let primaryKey: String
            let storeIdentifier: String?
            let typedPrimaryKey: IdentifierKeyValue?
            let uriRepresentation: String
        }
    }

    public init(from decoder: any Decoder) throws {
        let fields = try Representation(from: decoder).implementation
        let invalid = DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Invalid persistent identifier"))
        guard fields.isTemporary == (fields.storeIdentifier == nil) else { throw invalid }

        if let typedKey = fields.typedPrimaryKey {
            guard let store = fields.storeIdentifier,
                  let components = URLComponents(string: fields.uriRepresentation),
                  components.scheme == "developer-provided", components.host == store,
                  components.path == "/" + fields.entityName + "/" + fields.primaryKey,
                  components.port == nil, components.query == nil, components.fragment == nil,
                  components.user == nil, components.password == nil else { throw invalid }
            self.init(storeIdentifier: store, entityName: fields.entityName, savedOrder: nil,
                      primaryKey: fields.primaryKey, typedPrimaryKey: typedKey)
            return
        }

        guard fields.uriRepresentation.hasPrefix("urn:uuid:"),
              let token = UUID(uuidString: String(fields.uriRepresentation.dropFirst("urn:uuid:".count))) else {
            throw invalid
        }
        var order: UInt64?
        if !fields.isTemporary {
            guard let saved = UInt64(fields.primaryKey) else { throw invalid }
            order = saved
        }
        self.init(token: token, storeIdentifier: fields.storeIdentifier, entityName: fields.entityName,
                  savedOrder: order)
    }

    public func encode(to encoder: any Encoder) throws {
        let uri: String
        if let primaryKey, let storeIdentifier {
            // The factory identifier represents its logical key as URI components.
            var components = URLComponents()
            components.scheme = "developer-provided"
            components.host = storeIdentifier
            let allowed = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/%"))
            guard let entity = entityName.addingPercentEncoding(withAllowedCharacters: allowed),
                  let key = primaryKey.addingPercentEncoding(withAllowedCharacters: allowed) else {
                throw EncodingError.invalidValue(self, .init(codingPath: encoder.codingPath, debugDescription: "Invalid persistent identifier path"))
            }
            components.percentEncodedPath = "/" + entity + "/" + key
            guard let representation = components.string else {
                throw EncodingError.invalidValue(self, .init(codingPath: encoder.codingPath, debugDescription: "Invalid persistent identifier URI"))
            }
            uri = representation
        } else {
            uri = "urn:uuid:" + token.uuidString
        }
        let fields = Representation.Implementation(entityName: entityName, isTemporary: storeIdentifier == nil,
            primaryKey: primaryKey ?? savedOrder.map(String.init) ?? token.uuidString,
            storeIdentifier: storeIdentifier, typedPrimaryKey: typedPrimaryKey, uriRepresentation: uri)
        try Representation(implementation: fields).encode(to: encoder)
    }

    public static func identifier<T>(
        for storeIdentifier: String, entityName: String, primaryKey: T
    ) throws -> PersistentIdentifier where T: Comparable, T: CustomStringConvertible, T: Decodable, T: Encodable, T: Hashable {
        let typedKey = try JSONDecoder().decode(IdentifierKeyValue.self, from: JSONEncoder().encode(primaryKey))
        return PersistentIdentifier(storeIdentifier: storeIdentifier, entityName: entityName, savedOrder: nil,
                                    primaryKey: primaryKey.description, typedPrimaryKey: typedKey)
    }

    public struct ID: Hashable, Sendable {
        internal let identifier: PersistentIdentifier
    }
}

// Preserve the Codable primary key's value kinds without retaining a caller-owned object.
private indirect enum IdentifierKeyValue: Codable, Sendable {
    case null, boolean(Bool), integer(Int64), unsigned(UInt64), real(Double), string(String)
    case array([IdentifierKeyValue]), object([String: IdentifierKeyValue])

    init(from decoder: any Decoder) throws {
        let value = try decoder.singleValueContainer()
        if value.decodeNil() { self = .null }
        else if let decoded = try? value.decode(Bool.self) { self = .boolean(decoded) }
        else if let decoded = try? value.decode(Int64.self) { self = .integer(decoded) }
        else if let decoded = try? value.decode(UInt64.self) { self = .unsigned(decoded) }
        else if let decoded = try? value.decode(Double.self) { self = .real(decoded) }
        else if let decoded = try? value.decode(String.self) { self = .string(decoded) }
        else if let decoded = try? value.decode([IdentifierKeyValue].self) { self = .array(decoded) }
        else { self = .object(try value.decode([String: IdentifierKeyValue].self)) }
    }

    func encode(to encoder: any Encoder) throws {
        var value = encoder.singleValueContainer()
        switch self {
        case .null: try value.encodeNil()
        case .boolean(let item): try value.encode(item)
        case .integer(let item): try value.encode(item)
        case .unsigned(let item): try value.encode(item)
        case .real(let item): try value.encode(item)
        case .string(let item): try value.encode(item)
        case .array(let item): try value.encode(item)
        case .object(let item): try value.encode(item)
        }
    }
}

internal protocol OptionalValue {
    var isNil: Bool { get }
}

extension Optional: OptionalValue {
    var isNil: Bool { self == nil }
}

internal protocol ModelReference {
    static var target: any PersistentModel.Type? { get }
    static var multiple: Bool { get }
    var models: [any PersistentModel] { get }
    static func make(_ models: [any PersistentModel]) -> Any
}

extension Optional: ModelReference {
    static var target: (any PersistentModel.Type)? {
        (Wrapped.self as? any PersistentModel.Type) ?? (Wrapped.self as? any ModelReference.Type)?.target
    }
    static var multiple: Bool { (Wrapped.self as? any ModelReference.Type)?.multiple ?? false }
    var models: [any PersistentModel] {
        switch self {
        case .none: return []
        case .some(let value): return referencedModels(value)
        }
    }
    static func make(_ models: [any PersistentModel]) -> Any {
        if let type = Wrapped.self as? any ModelReference.Type {
            return Optional.some(type.make(models) as! Wrapped) as Any
        }
        return (models.first as? Wrapped) as Any
    }
}

extension Array: ModelReference {
    static var target: (any PersistentModel.Type)? { Element.self as? any PersistentModel.Type }
    static var multiple: Bool { true }
    var models: [any PersistentModel] { compactMap { $0 as? any PersistentModel } }
    static func make(_ models: [any PersistentModel]) -> Any { models.compactMap { $0 as? Element } }
}

internal func referencedModels(_ value: Any) -> [any PersistentModel] {
    if let model = value as? any PersistentModel { return [model] }
    return (value as? any ModelReference)?.models ?? []
}

internal func destination(_ type: Any.Type) -> (any PersistentModel.Type)? {
    (type as? any PersistentModel.Type) ?? (type as? any ModelReference.Type)?.target
}

internal func inverseProperty(
    for key: AnyKeyPath, owner: any PersistentModel.Type, target: any PersistentModel.Type
) -> Schema.PropertyMetadata? {
    let properties = owner.schemaMetadata
    let candidates = target.schemaMetadata.filter {
        destination(Swift.type(of: $0.keypath).valueType) == owner
    }
    let explicit = (properties.first { $0.keypath == key }?.metadata as? Schema.Relationship)?.inverseKeyPath
    if let explicit { return candidates.first { $0.keypath == explicit } }
    if let incoming = candidates.first(where: {
        ($0.metadata as? Schema.Relationship)?.inverseKeyPath == key
    }) { return incoming }
    guard candidates.count == 1, let candidate = candidates.first,
          (candidate.metadata as? Schema.Relationship)?.inverseKeyPath == nil,
          properties.filter({
              destination(Swift.type(of: $0.keypath).valueType) == target
          }).count == 1 else { return nil }
    return candidate
}

internal class MemoryState {
    var values: [AnyKeyPath: Any] = [:]
    var identifier: PersistentIdentifier
    weak var context: ModelContext?
    var dirty = false
    var inserted = false
    var changedKeys = Set<AnyKeyPath>()
    var originalMemberships: [AnyKeyPath: [UUID]] = [:]
    var implicitMemberships = Set<AnyKeyPath>()
    var unresolvedRequiredInverses = Set<AnyKeyPath>()
    var unresolvedRollbackReferences = Set<AnyKeyPath>()
    var deferredInverseRepairs: [AnyKeyPath: any PersistentModel] = [:]
    var deleted = false
    var invalidated = false
    private var initializedRelationships = false
    private var pendingInitialReferences: [AnyKeyPath: Set<ObjectIdentifier>] = [:]

    init(type: any PersistentModel.Type) {
        identifier = PersistentIdentifier(entityName: String(describing: type))
    }

    func savepoint() -> () -> Void {
        { [values, identifier, context, dirty, inserted, changedKeys, originalMemberships,
           implicitMemberships, unresolvedRequiredInverses, unresolvedRollbackReferences, deferredInverseRepairs, deleted,
           invalidated, initializedRelationships, pendingInitialReferences] in
            self.values = values
            self.identifier = identifier
            self.context = context
            self.dirty = dirty
            self.inserted = inserted
            self.changedKeys = changedKeys
            self.originalMemberships = originalMemberships
            self.implicitMemberships = implicitMemberships
            self.unresolvedRequiredInverses = unresolvedRequiredInverses
            self.unresolvedRollbackReferences = unresolvedRollbackReferences
            self.deferredInverseRepairs = deferredInverseRepairs
            self.deleted = deleted
            self.invalidated = invalidated
            self.initializedRelationships = initializedRelationships
            self.pendingInitialReferences = pendingInitialReferences
        }
    }

    func prepareInitialRelationships() {
        guard !initializedRelationships else { return }
        initializedRelationships = true
        // Values initialized before self is fully initialized defer inverse links.
        // Ordinary setter calls after initialization use write immediately.
        guard identifier.storeIdentifier == nil else { return }
        for (key, value) in values where destination(Swift.type(of: key).valueType) != nil {
            if let type = Swift.type(of: key).valueType as? any ModelReference.Type,
               type.multiple, (value as? any OptionalValue)?.isNil == true {
                values[key] = type.make([])
            }
            let references = Set(referencedModels(value).map(ObjectIdentifier.init))
            if !references.isEmpty { pendingInitialReferences[key] = references }
        }
    }

    func finishInitialRelationships(owner: any PersistentModel) {
        let pending = pendingInitialReferences
        pendingInitialReferences.removeAll()
        for (key, identifiers) in pending {
            guard let value = values[key] else { continue }
            for target in referencedModels(value) where identifiers.contains(ObjectIdentifier(target)) {
                let required = Swift.type(of: key).valueType is any PersistentModel.Type
                updateInverse(target, owner: owner, key: key, adding: true, markDirty: !required)
            }
        }
    }

    func removeInverse(forKey key: AnyKeyPath, owner: any PersistentModel) {
        guard let value = values[key] else { return }
        let pending = pendingInitialReferences.removeValue(forKey: key) ?? []
        for target in referencedModels(value) where !pending.contains(ObjectIdentifier(target)) {
            updateInverse(target, owner: owner, key: key, adding: false)
        }
    }

    func read<V>(_ key: AnyKeyPath) -> V {
        guard !invalidated else { nashiUnimplemented("PersistentModel.getTransformableValue(forKey:)") }
        guard !unresolvedRollbackReferences.contains(key) else { nashiUnimplemented("BackingData.getValue(forKey:)") }
        guard let value = values[key] as? V else { nashiUnimplemented("BackingData.getValue(forKey:)") }
        return value
    }

    func write(_ key: AnyKeyPath, _ incoming: Any, owner: any PersistentModel, markDirty: Bool = true) {
        defer { if let context { QueryChange.post(context) } }
        unresolvedRollbackReferences.remove(key)
        let value: Any
        if let type = Swift.type(of: key).valueType as? any ModelReference.Type,
           type.target != nil, type.multiple, (incoming as? any OptionalValue)?.isNil == true {
            value = type.make([])
        } else {
            value = incoming
        }
        deferredInverseRepairs.removeValue(forKey: key)
        unresolvedRequiredInverses.remove(key)
        let previous = values.updateValue(value, forKey: key)
        if context != nil, !inserted,
           let reference = Swift.type(of: key).valueType as? any ModelReference.Type,
           reference.target != nil, reference.multiple {
            if originalMemberships[key] == nil {
                originalMemberships[key] = previous.map(referencedModels)?.map { $0.persistentModelID.token } ?? []
                if !markDirty { implicitMemberships.insert(key) }
            }
            if markDirty { implicitMemberships.remove(key) }
        }
        let pending = pendingInitialReferences[key] ?? []
        if context != nil {
            if markDirty { dirty = true }
            changedKeys.insert(key)
        }
        guard destination(type(of: key).valueType) != nil else { return }
        let old = previous.map(referencedModels) ?? []
        let new = referencedModels(value)
        var seen = Set<ObjectIdentifier>()
        let distinct = new.filter { seen.insert(ObjectIdentifier($0)).inserted }
        if let collection = type(of: key).valueType as? any ModelReference.Type, new.count != distinct.count {
            values[key] = collection.make(distinct)
        }
        let remaining = pending.intersection(distinct.map(ObjectIdentifier.init))
        pendingInitialReferences[key] = remaining.isEmpty ? nil : remaining
        for target in old where !distinct.contains(where: { $0 === target }) && !pending.contains(ObjectIdentifier(target)) {
            updateInverse(target, owner: owner, key: key, adding: false, markDirty: markDirty,
                          reassigning: Swift.type(of: key).valueType is any PersistentModel.Type && !distinct.isEmpty)
        }
        for target in distinct where !old.contains(where: { $0 === target }) {
            updateInverse(target, owner: owner, key: key, adding: true, markDirty: markDirty)
            context?.insertModel(target)
        }
        // An inverse write can attach this model during the assignment itself.
        if context != nil {
            if markDirty { dirty = true }
            changedKeys.insert(key)
        }
    }

    private func updateInverse(_ target: any PersistentModel, owner: any PersistentModel, key: AnyKeyPath,
                               adding: Bool, markDirty: Bool = true, reassigning: Bool = false) {
        guard let inverse = inverseProperty(for: key, owner: type(of: owner), target: type(of: target)) else { return }
        let state = target.memory
        let existing = state.values[inverse.keypath].map(referencedModels) ?? []
        var next = existing.filter { $0 !== owner }
        if adding {
            if existing.contains(where: { $0 === owner }) {
                state.unresolvedRequiredInverses.remove(inverse.keypath)
                return
            }
            if (type(of: inverse.keypath).valueType as? any ModelReference.Type)?.multiple != true { next = [] }
            next.append(owner)
        } else if next.count == existing.count {
            // Reassigning a displaced required partner clears its former owner's
            // optional to-one slot. The current partner's required link survives
            // and restores that slot on save (Store memo U9).
            if reassigning, let partner = existing.first,
               let reference = Swift.type(of: inverse.keypath).valueType as? any ModelReference.Type,
               !reference.multiple, state.context != nil, state.context === context {
                state.write(inverse.keypath, reference.make([]), owner: target, markDirty: markDirty)
                state.deferredInverseRepairs[inverse.keypath] = partner
            }
            return
        }
        if let reference = type(of: inverse.keypath).valueType as? any ModelReference.Type {
            state.write(inverse.keypath, reference.make(next), owner: target, markDirty: markDirty)
        } else if let first = next.first {
            state.write(inverse.keypath, first, owner: target, markDirty: markDirty)
        } else if state.context != nil {
            // A required inverse keeps its held value until validation at save.
            state.dirty = true
            state.changedKeys.insert(inverse.keypath)
            state.unresolvedRequiredInverses.insert(inverse.keypath)
        }
    }
}

internal final class MemoryBacking<M: PersistentModel>: MemoryState, BackingData {
    typealias Model = M
    required init(for modelType: M.Type) { super.init(type: modelType) }
    var metadata: Any { M.schemaMetadata }
    var persistentModelID: PersistentIdentifier? {
        get { identifier }
        set { if let newValue { identifier = newValue } }
    }
    func getTransformableValue<Value>(forKey: KeyPath<M, Value>) -> Value { read(forKey) }
    func setTransformableValue<Value>(forKey: KeyPath<M, Value>, to newValue: Value) { values[forKey] = newValue }
    func getValue<Value>(forKey: KeyPath<M, Value>) -> Value where Value: PersistentModel { read(forKey) }
    func getValue<Value, OtherModel>(forKey: KeyPath<M, Value>) -> Value where Value: RelationshipCollection, OtherModel == Value.PersistentElement { read(forKey) }
    func getValue<Value>(forKey: KeyPath<M, Value>) -> Value where Value: Decodable { read(forKey) }
    func getValue<Value>(forKey: KeyPath<M, Value?>) -> Value? where Value: PersistentModel { read(forKey) }
    func getValue<Value, OtherModel>(forKey: KeyPath<M, Value>) -> Value where Value: Decodable, Value: RelationshipCollection, OtherModel == Value.PersistentElement { read(forKey) }
    func setValue<Value>(forKey: KeyPath<M, Value>, to newValue: Value) where Value: Encodable { values[forKey] = newValue }
    func setValue<Value, OtherModel>(forKey: KeyPath<M, Value>, to newValue: Value) where Value: Encodable, Value: RelationshipCollection, OtherModel == Value.PersistentElement { values[forKey] = newValue }
    func setValue<Value>(forKey: KeyPath<M, Value>, to newValue: Value) where Value: PersistentModel { values[forKey] = newValue }
    func setValue<Value, OtherModel>(forKey: KeyPath<M, Value>, to newValue: Value) where Value: RelationshipCollection, OtherModel == Value.PersistentElement { values[forKey] = newValue }
    func setValue<Value>(forKey: KeyPath<M, Value?>, to newValue: Value?) where Value: PersistentModel { values[forKey] = newValue }
}
