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
    public var id: PersistentIdentifier {
        nashiUnimplemented("PersistentModel.id")
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        nashiUnimplemented("PersistentModel.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("PersistentModel.hash(into:)")
    }

    public var persistentModelID: PersistentIdentifier {
        nashiUnimplemented("PersistentModel.persistentModelID")
    }

    public var modelContext: ModelContext? {
        nashiUnimplemented("PersistentModel.modelContext")
    }

    public var hasChanges: Bool {
        nashiUnimplemented("PersistentModel.hasChanges")
    }

    public var isDeleted: Bool {
        nashiUnimplemented("PersistentModel.isDeleted")
    }

    public func getTransformableValue<Value>(forKey: KeyPath<Self, Value>) -> Value {
        nashiUnimplemented("PersistentModel.getTransformableValue(forKey:)")
    }

    public func setTransformableValue<Value>(forKey: KeyPath<Self, Value>, to newValue: Value) {
        nashiUnimplemented("PersistentModel.setTransformableValue(forKey:to:)")
    }

    public func getValue<Value, OtherModel>(
        forKey: KeyPath<Self, Value>
    ) -> Value where Value: Decodable, Value: RelationshipCollection, OtherModel == Value.PersistentElement {
        nashiUnimplemented("PersistentModel.getValue(forKey:)")
    }

    public func getValue<Value>(forKey: KeyPath<Self, Value>) -> Value where Value: Decodable {
        nashiUnimplemented("PersistentModel.getValue(forKey:)")
    }

    public func getValue<Value>(forKey: KeyPath<Self, Value>) -> Value where Value: PersistentModel {
        nashiUnimplemented("PersistentModel.getValue(forKey:)")
    }

    public func getValue<Value, OtherModel>(
        forKey: KeyPath<Self, Value>
    ) -> Value where Value: RelationshipCollection, OtherModel == Value.PersistentElement {
        nashiUnimplemented("PersistentModel.getValue(forKey:)")
    }

    public func getValue<Value>(forKey: KeyPath<Self, Value?>) -> Value? where Value: PersistentModel {
        nashiUnimplemented("PersistentModel.getValue(forKey:)")
    }

    public func setValue<Value, OtherModel>(
        forKey: KeyPath<Self, Value>,
        to newValue: Value
    ) where Value: Encodable, Value: RelationshipCollection, OtherModel == Value.PersistentElement {
        nashiUnimplemented("PersistentModel.setValue(forKey:to:)")
    }

    public func setValue<Value, OtherModel>(
        forKey: KeyPath<Self, Value>,
        to newValue: Value
    ) where Value: RelationshipCollection, OtherModel == Value.PersistentElement {
        nashiUnimplemented("PersistentModel.setValue(forKey:to:)")
    }

    public func setValue<Value>(forKey: KeyPath<Self, Value?>, to newValue: Value?) where Value: PersistentModel {
        nashiUnimplemented("PersistentModel.setValue(forKey:to:)")
    }

    public func setValue<Value>(forKey: KeyPath<Self, Value>, to newValue: Value) where Value: PersistentModel {
        nashiUnimplemented("PersistentModel.setValue(forKey:to:)")
    }

    public func setValue<Value>(forKey: KeyPath<Self, Value>, to newValue: Value) where Value: Encodable {
        nashiUnimplemented("PersistentModel.setValue(forKey:to:)")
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

extension Optional: RelationshipCollection where Wrapped: RelationshipCollection {
    public typealias PersistentElement = Wrapped.PersistentElement
}

public struct PersistentIdentifier: Hashable, Comparable, Codable, Identifiable, Sendable {
    public static func == (lhs: PersistentIdentifier, rhs: PersistentIdentifier) -> Bool {
        nashiUnimplemented("PersistentIdentifier.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("PersistentIdentifier.hash(into:)")
    }

    public static func < (lhs: PersistentIdentifier, rhs: PersistentIdentifier) -> Bool {
        nashiUnimplemented("PersistentIdentifier.<(_:_:)")
    }

    public init(from decoder: any Decoder) throws {
        nashiUnimplemented("PersistentIdentifier.init(from:)")
    }

    public func encode(to encoder: any Encoder) throws {
        nashiUnimplemented("PersistentIdentifier.encode(to:)")
    }

    public var id: PersistentIdentifier.ID {
        nashiUnimplemented("PersistentIdentifier.id")
    }

    public var storeIdentifier: String? {
        nashiUnimplemented("PersistentIdentifier.storeIdentifier")
    }

    public var entityName: String {
        nashiUnimplemented("PersistentIdentifier.entityName")
    }

    public static func identifier<T>(
        for storeIdentifier: String,
        entityName: String,
        primaryKey: T
    ) throws -> PersistentIdentifier where T: Comparable, T: CustomStringConvertible, T: Decodable, T: Encodable, T: Hashable {
        nashiUnimplemented("PersistentIdentifier.identifier(for:entityName:primaryKey:)")
    }

    public struct ID: Hashable, Sendable {
        public static func == (lhs: PersistentIdentifier.ID, rhs: PersistentIdentifier.ID) -> Bool {
            nashiUnimplemented("PersistentIdentifier.ID.==(_:_:)")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("PersistentIdentifier.ID.hash(into:)")
        }
    }
}
