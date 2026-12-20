// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
internal import NashiRuntime

public protocol DataStoreConfiguration: Hashable {
    var name: String { get }
    var schema: Schema? { get set }
}

public struct ModelConfiguration: DataStoreConfiguration, CustomDebugStringConvertible, Sendable {
    public static func == (lhs: ModelConfiguration, rhs: ModelConfiguration) -> Bool {
        nashiUnimplemented("ModelConfiguration.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("ModelConfiguration.hash(into:)")
    }

    public var name: String {
        nashiUnimplemented("ModelConfiguration.name")
    }

    public init(
        _ name: String? = nil,
        schema: Schema? = nil,
        isStoredInMemoryOnly: Bool = false,
        allowsSave: Bool = true,
        groupContainer: ModelConfiguration.GroupContainer = .automatic,
        cloudKitDatabase: ModelConfiguration.CloudKitDatabase = .automatic
    ) {
        nashiUnimplemented("ModelConfiguration.init(_:schema:isStoredInMemoryOnly:allowsSave:groupContainer:cloudKitDatabase:)")
    }

    public var debugDescription: String {
        nashiUnimplemented("ModelConfiguration.debugDescription")
    }

    public init(isStoredInMemoryOnly: Bool = false) {
        nashiUnimplemented("ModelConfiguration.init(isStoredInMemoryOnly:)")
    }

    public init(for forTypes: any PersistentModel.Type..., isStoredInMemoryOnly: Bool = false) {
        nashiUnimplemented("ModelConfiguration.init(for:isStoredInMemoryOnly:)")
    }

    public init(
        _ name: String? = nil,
        schema: Schema? = nil,
        url: URL,
        allowsSave: Bool = true,
        cloudKitDatabase: ModelConfiguration.CloudKitDatabase = .automatic
    ) {
        nashiUnimplemented("ModelConfiguration.init(_:schema:url:allowsSave:cloudKitDatabase:)")
    }

    public var url: URL {
        nashiUnimplemented("ModelConfiguration.url")
    }

    public var allowsSave: Bool {
        nashiUnimplemented("ModelConfiguration.allowsSave")
    }

    public var isStoredInMemoryOnly: Bool {
        nashiUnimplemented("ModelConfiguration.isStoredInMemoryOnly")
    }

    public var cloudKitContainerIdentifier: String? {
        nashiUnimplemented("ModelConfiguration.cloudKitContainerIdentifier")
    }

    public var cloudKitDatabase: ModelConfiguration.CloudKitDatabase {
        nashiUnimplemented("ModelConfiguration.cloudKitDatabase")
    }

    public var groupAppContainerIdentifier: String? {
        nashiUnimplemented("ModelConfiguration.groupAppContainerIdentifier")
    }

    public var groupContainer: ModelConfiguration.GroupContainer {
        nashiUnimplemented("ModelConfiguration.groupContainer")
    }

    public var schema: Schema? {
        get { nashiUnimplemented("ModelConfiguration.schema") }
        set { nashiUnimplemented("ModelConfiguration.schema") }
    }

    public struct GroupContainer: Sendable {
        public static var automatic: ModelConfiguration.GroupContainer {
            nashiUnimplemented("ModelConfiguration.GroupContainer.automatic")
        }

        public static var none: ModelConfiguration.GroupContainer {
            nashiUnimplemented("ModelConfiguration.GroupContainer.none")
        }

        public static func identifier(_ groupName: String) -> ModelConfiguration.GroupContainer {
            nashiUnimplemented("ModelConfiguration.GroupContainer.identifier(_:)")
        }
    }

    public struct CloudKitDatabase: Sendable {
        public static var automatic: ModelConfiguration.CloudKitDatabase {
            nashiUnimplemented("ModelConfiguration.CloudKitDatabase.automatic")
        }

        public static var none: ModelConfiguration.CloudKitDatabase {
            nashiUnimplemented("ModelConfiguration.CloudKitDatabase.none")
        }

        public static func `private`(_ privateDBName: String) -> ModelConfiguration.CloudKitDatabase {
            nashiUnimplemented("ModelConfiguration.CloudKitDatabase.private(_:)")
        }
    }
}

public class ModelContainer: Equatable, @unchecked Sendable {
    public init(
        for givenSchema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
        configurations: [ModelConfiguration]
    ) throws {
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

    public static func == (lhs: ModelContainer, rhs: ModelContainer) -> Bool {
        nashiUnimplemented("ModelContainer.==(_:_:)")
    }

    public convenience init(
        for forTypes: any PersistentModel.Type...,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
        configurations: ModelConfiguration...
    ) throws {
        nashiUnimplemented("ModelContainer.init(for:migrationPlan:configurations:)")
    }

    public convenience init(
        for givenSchema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
        configurations: ModelConfiguration...
    ) throws {
        nashiUnimplemented("ModelContainer.init(for:migrationPlan:configurations:)")
    }

    public convenience init(
        for forTypes: any PersistentModel.Type...,
        configurations: any DataStoreConfiguration...
    ) throws {
        nashiUnimplemented("ModelContainer.init(for:configurations:)")
    }

    public var schema: Schema {
        nashiUnimplemented("ModelContainer.schema")
    }

    public var migrationPlan: (any SchemaMigrationPlan.Type)? {
        nashiUnimplemented("ModelContainer.migrationPlan")
    }

    public func deleteAllData() {
        nashiUnimplemented("ModelContainer.deleteAllData()")
    }

    public func erase() throws {
        nashiUnimplemented("ModelContainer.erase()")
    }
}

public struct SwiftDataError: Error, Hashable, Sendable {
    public static func == (lhs: SwiftDataError, rhs: SwiftDataError) -> Bool {
        nashiUnimplemented("SwiftDataError.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("SwiftDataError.hash(into:)")
    }

    public static var includePendingChangesWithBatchSize: SwiftDataError {
        nashiUnimplemented("SwiftDataError.includePendingChangesWithBatchSize")
    }

    public static var sortingPendingChangesWithIdentifiers: SwiftDataError {
        nashiUnimplemented("SwiftDataError.sortingPendingChangesWithIdentifiers")
    }

    public static var unsupportedKeyPath: SwiftDataError {
        nashiUnimplemented("SwiftDataError.unsupportedKeyPath")
    }

    public static var unsupportedPredicate: SwiftDataError {
        nashiUnimplemented("SwiftDataError.unsupportedPredicate")
    }

    public static var unsupportedSortDescriptor: SwiftDataError {
        nashiUnimplemented("SwiftDataError.unsupportedSortDescriptor")
    }

    public static var historyTokenExpired: SwiftDataError {
        nashiUnimplemented("SwiftDataError.historyTokenExpired")
    }

    public static var invalidTransactionFetchRequest: SwiftDataError {
        nashiUnimplemented("SwiftDataError.invalidTransactionFetchRequest")
    }

    public static var configurationFileNameContainsInvalidCharacters: SwiftDataError {
        nashiUnimplemented("SwiftDataError.configurationFileNameContainsInvalidCharacters")
    }

    public static var configurationFileNameTooLong: SwiftDataError {
        nashiUnimplemented("SwiftDataError.configurationFileNameTooLong")
    }

    public static var configurationSchemaNotFoundInContainerSchema: SwiftDataError {
        nashiUnimplemented("SwiftDataError.configurationSchemaNotFoundInContainerSchema")
    }

    public static var duplicateConfiguration: SwiftDataError {
        nashiUnimplemented("SwiftDataError.duplicateConfiguration")
    }

    public static var loadIssueModelContainer: SwiftDataError {
        nashiUnimplemented("SwiftDataError.loadIssueModelContainer")
    }

    public static var modelValidationFailure: SwiftDataError {
        nashiUnimplemented("SwiftDataError.modelValidationFailure")
    }

    public static var missingModelContext: SwiftDataError {
        nashiUnimplemented("SwiftDataError.missingModelContext")
    }

    public static var backwardMigration: SwiftDataError {
        nashiUnimplemented("SwiftDataError.backwardMigration")
    }

    public static var unknownSchema: SwiftDataError {
        nashiUnimplemented("SwiftDataError.unknownSchema")
    }

    public static func ~= (lhs: SwiftDataError, rhs: any Error) -> Bool {
        nashiUnimplemented("SwiftDataError.~=(_:_:)")
    }
}
