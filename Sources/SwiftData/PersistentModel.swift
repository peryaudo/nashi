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
        state.finishInitialization(owner: self)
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

    internal init(token: UUID = UUID(), storeIdentifier: String? = nil, entityName: String,
                  savedOrder: UInt64? = nil, primaryKey: String? = nil) {
        self.token = token
        self.storeIdentifier = storeIdentifier
        self.entityName = entityName
        self.savedOrder = savedOrder
        self.primaryKey = primaryKey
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
        guard let leftStore = lhs.storeIdentifier, let rightStore = rhs.storeIdentifier else {
            nashiUnimplemented("PersistentIdentifier.<(_:_:)")
        }
        if leftStore != rightStore { return leftStore < rightStore }
        if lhs.entityName != rhs.entityName { return lhs.entityName < rhs.entityName }
        if let left = lhs.primaryKey, let right = rhs.primaryKey { return left < right }
        if let left = lhs.savedOrder, let right = rhs.savedOrder { return left < right }
        nashiUnimplemented("PersistentIdentifier.<(_:_:)")
    }

    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("PersistentIdentifier.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("PersistentIdentifier.encode(to:)")
    }

    public static func identifier<T>(
        for storeIdentifier: String, entityName: String, primaryKey: T
    ) throws -> PersistentIdentifier where T: Comparable, T: CustomStringConvertible, T: Decodable, T: Encodable, T: Hashable {
        PersistentIdentifier(storeIdentifier: storeIdentifier, entityName: entityName, primaryKey: primaryKey.description)
    }

    public struct ID: Hashable, Sendable {
        internal let identifier: PersistentIdentifier
    }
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

internal class MemoryState {
    var values: [AnyKeyPath: Any] = [:]
    var identifier: PersistentIdentifier
    weak var context: ModelContext?
    var dirty = false
    var changedKeys = Set<AnyKeyPath>()
    var deleted = false
    private var initializedRelationships = false
    private var pendingInitialCollections = Set<AnyKeyPath>()

    init(type: any PersistentModel.Type) {
        identifier = PersistentIdentifier(entityName: String(describing: type))
    }

    func finishInitialization(owner: any PersistentModel) {
        guard !initializedRelationships else { return }
        initializedRelationships = true
        // Materialized rows already have saved inverse links.
        guard identifier.storeIdentifier == nil else { return }
        let initialReferences = values.filter { destination(Swift.type(of: $0.key).valueType) != nil }
        for (key, value) in initialReferences {
            if (Swift.type(of: key).valueType as? any ModelReference.Type)?.multiple == true {
                pendingInitialCollections.insert(key)
            } else {
                values.removeValue(forKey: key)
                write(key, value, owner: owner)
            }
        }
    }

    func finishInitialCollections(owner: any PersistentModel) {
        for key in pendingInitialCollections {
            if let value = values[key] { write(key, value, owner: owner) }
        }
    }

    func read<V>(_ key: AnyKeyPath) -> V {
        guard let value = values[key] as? V else { nashiUnimplemented("BackingData.getValue(forKey:)") }
        return value
    }

    func write(_ key: AnyKeyPath, _ value: Any, owner: any PersistentModel) {
        let previous = values.updateValue(value, forKey: key)
        let hadPendingInverse = pendingInitialCollections.remove(key) != nil
        if context != nil {
            dirty = true
            changedKeys.insert(key)
        }
        guard destination(type(of: key).valueType) != nil else { return }
        let old = hadPendingInverse ? [] : previous.map(referencedModels) ?? []
        let new = referencedModels(value)
        var seen = Set<ObjectIdentifier>()
        let distinct = new.filter { seen.insert(ObjectIdentifier($0)).inserted }
        if let collection = type(of: key).valueType as? any ModelReference.Type, new.count != distinct.count {
            values[key] = collection.make(distinct)
        }
        for target in old where !distinct.contains(where: { $0 === target }) {
            updateInverse(target, owner: owner, key: key, adding: false)
        }
        for target in distinct where !old.contains(where: { $0 === target }) {
            updateInverse(target, owner: owner, key: key, adding: true)
            context?.insertModel(target)
        }
    }

    private func updateInverse(_ target: any PersistentModel, owner: any PersistentModel, key: AnyKeyPath, adding: Bool) {
        let property = type(of: owner).schemaMetadata.first { $0.keypath == key }
        let explicit = (property?.metadata as? Schema.Relationship)?.inverseKeyPath
        let candidates = type(of: target).schemaMetadata.filter {
            destination(type(of: $0.keypath).valueType) == type(of: owner)
        }
        let inverse = candidates.first { $0.keypath == explicit || ($0.metadata as? Schema.Relationship)?.inverseKeyPath == key }
            ?? (candidates.count == 1 ? candidates.first : nil)
        guard let inverse else { return }
        let state = target.memory
        let existing = state.values[inverse.keypath].map(referencedModels) ?? []
        var next = existing.filter { $0 !== owner }
        if adding {
            if existing.contains(where: { $0 === owner }) { return }
            if (type(of: inverse.keypath).valueType as? any ModelReference.Type)?.multiple != true { next = [] }
            next.append(owner)
        } else if next.count == existing.count { return }
        if let reference = type(of: inverse.keypath).valueType as? any ModelReference.Type {
            state.write(inverse.keypath, reference.make(next), owner: target)
        } else if let first = next.first {
            state.write(inverse.keypath, first, owner: target)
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
