// SPDX-License-Identifier: Apache-2.0
// Declaration inventory: docs/spec/SwiftData/FirstAppInventory.md and api-docs/SwiftData.json.
import Foundation
@_exported import Observation
@_exported import NashiSwiftDataSupport
internal import NashiRuntime

@attached(member, conformances: Observable, PersistentModel, Sendable,
          names: named(_$backingData), named(persistentBackingData), named(schemaMetadata),
          named(init), named(_$observationRegistrar), named(_SwiftDataNoType), named(access), named(withMutation), named(shouldNotifyObservers))
@attached(memberAttribute)
@attached(extension, conformances: Observable, PersistentModel, Sendable)
public macro Model() = #externalMacro(module: "NashiSwiftDataMacros", type: "ModelMacro")

@attached(peer)
public macro Attribute(_ options: Schema.Attribute.Option..., originalName: String? = nil,
                       hashModifier: String? = nil) = #externalMacro(module: "NashiSwiftDataMacros", type: "AttributeMacro")

@attached(peer)
public macro Relationship(_ options: Schema.Relationship.Option...,
                          deleteRule: Schema.Relationship.DeleteRule = .nullify,
                          minimumModelCount: Int? = 0, maximumModelCount: Int? = 0,
                          originalName: String? = nil, inverse: AnyKeyPath? = nil,
                          hashModifier: String? = nil) = #externalMacro(module: "NashiSwiftDataMacros", type: "RelationshipMacro")

@attached(peer)
public macro Transient() = #externalMacro(module: "NashiSwiftDataMacros", type: "TransientMacro")

@attached(member, names: named(modelExecutor), named(modelContainer), named(init))
@attached(extension, conformances: ModelActor)
public macro ModelActor() = #externalMacro(module: "NashiSwiftDataMacros", type: "ModelActorMacro")

public protocol PersistentModel: AnyObject, Observable, Hashable, Identifiable, SendableMetatype {}

// Persistent identity is assigned and maintained by SwiftData/Store.
public struct PersistentIdentifier: Hashable {
    public static func == (lhs: PersistentIdentifier, rhs: PersistentIdentifier) -> Bool {
        nashiUnimplemented("PersistentIdentifier.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("PersistentIdentifier.hash(into:)")
    }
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
}

public protocol ModelActor: Actor {
    nonisolated var modelContainer: ModelContainer { get }
    var modelContext: ModelContext { get }
}

extension ModelActor {
    public var modelContext: ModelContext {
        nashiUnimplemented("ModelActor.modelContext")
    }
}

public final class Schema {
    public init(_ types: [any PersistentModel.Type], version: Schema.Version = Version(1, 0, 0)) {
        nashiUnimplemented("Schema.init(_:version:)")
    }

    public struct Version {
        public init(_ major: Int, _ minor: Int, _ patch: Int) {
            nashiUnimplemented("Schema.Version.init(_:_:_:)")
        }
    }

    public class Attribute {
        public struct Option {
            public static var unique: Schema.Attribute.Option {
                nashiUnimplemented("Schema.Attribute.Option.unique")
            }
        }
    }

    public final class Relationship {
        public struct Option {}

        public enum DeleteRule {
            case nullify
        }
    }
}

public protocol SchemaMigrationPlan: SendableMetatype {}

public protocol DataStoreConfiguration: Hashable {
    var name: String { get }
}

public struct ModelConfiguration {
    public var name: String { nashiUnimplemented("ModelConfiguration.name") }

    public init(_ name: String? = nil, schema: Schema? = nil,
                isStoredInMemoryOnly: Bool = false, allowsSave: Bool = true,
                groupContainer: ModelConfiguration.GroupContainer = .automatic,
                cloudKitDatabase: ModelConfiguration.CloudKitDatabase = .automatic) {
        nashiUnimplemented("ModelConfiguration.init(_:schema:isStoredInMemoryOnly:allowsSave:groupContainer:cloudKitDatabase:)")
    }

    public struct GroupContainer {
        public static var automatic: ModelConfiguration.GroupContainer {
            nashiUnimplemented("ModelConfiguration.GroupContainer.automatic")
        }
    }

    public struct CloudKitDatabase {
        public static var automatic: ModelConfiguration.CloudKitDatabase {
            nashiUnimplemented("ModelConfiguration.CloudKitDatabase.automatic")
        }
    }
}

extension ModelConfiguration: Hashable {
    public static func == (lhs: ModelConfiguration, rhs: ModelConfiguration) -> Bool {
        nashiUnimplemented("ModelConfiguration.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("ModelConfiguration.hash(into:)")
    }
}

extension ModelConfiguration: DataStoreConfiguration {}

public class ModelContainer: @unchecked Sendable {
    public init(for givenSchema: Schema, migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
                configurations: [ModelConfiguration]) throws {
        nashiUnimplemented("ModelContainer.init(for:migrationPlan:configurations:)")
    }

    public init(for givenSchema: Schema, configurations: [any DataStoreConfiguration]) throws {
        nashiUnimplemented("ModelContainer.init(for:configurations:)")
    }

    public var configurations: Set<ModelConfiguration> {
        get { nashiUnimplemented("ModelContainer.configurations") }
        set { nashiUnimplemented("ModelContainer.configurations") }
    }

    @MainActor public var mainContext: ModelContext {
        nashiUnimplemented("ModelContainer.mainContext")
    }
}

public class ModelContext {
    public func fetch<T>(_ descriptor: FetchDescriptor<T>) throws -> [T] where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetch(_:)")
    }

    public func insert<T>(_ model: T) where T: PersistentModel {
        nashiUnimplemented("ModelContext.insert(_:)")
    }

    public func transaction(block: () throws -> Void) throws {
        nashiUnimplemented("ModelContext.transaction(block:)")
    }
}

public struct FetchDescriptor<T> where T: PersistentModel {
    public init(predicate: Predicate<T>? = nil, sortBy: [SortDescriptor<T>] = []) {
        nashiUnimplemented("FetchDescriptor.init(predicate:sortBy:)")
    }
}
