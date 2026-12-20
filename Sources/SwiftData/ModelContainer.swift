// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
internal import NashiRuntime

public protocol DataStoreConfiguration: Hashable {
    var name: String { get }
    var schema: Schema? { get set }
}

public struct ModelConfiguration: DataStoreConfiguration, CustomDebugStringConvertible, Identifiable, Sendable {
    public var id: URL { url }
    public static func == (lhs: ModelConfiguration, rhs: ModelConfiguration) -> Bool {
        lhs.name == rhs.name && lhs.schema == rhs.schema && lhs.isStoredInMemoryOnly == rhs.isStoredInMemoryOnly && lhs.allowsSave == rhs.allowsSave
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(schema)
        hasher.combine(isStoredInMemoryOnly)
        hasher.combine(allowsSave)
    }

    public private(set) var name: String = "default"

    public init(
        _ name: String? = nil,
        schema: Schema? = nil,
        isStoredInMemoryOnly: Bool = false,
        allowsSave: Bool = true,
        groupContainer: ModelConfiguration.GroupContainer = .automatic,
        cloudKitDatabase: ModelConfiguration.CloudKitDatabase = .automatic
    ) {
        self.name = name ?? "default"
        self.schema = schema
        self.isStoredInMemoryOnly = isStoredInMemoryOnly
        self.allowsSave = allowsSave
        self.groupContainer = groupContainer
        self.cloudKitDatabase = cloudKitDatabase
    }

    public var debugDescription: String {
        nashiUnimplemented("ModelConfiguration.debugDescription")
    }

    public init(isStoredInMemoryOnly: Bool = false) {
        self.init(nil, isStoredInMemoryOnly: isStoredInMemoryOnly)
    }

    public init(for forTypes: any PersistentModel.Type..., isStoredInMemoryOnly: Bool = false) {
        self.init(nil, schema: Schema(forTypes), isStoredInMemoryOnly: isStoredInMemoryOnly)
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
        guard isStoredInMemoryOnly else { nashiUnimplemented("ModelConfiguration.url") }
        return URL(fileURLWithPath: "/dev/null")
    }

    public private(set) var allowsSave: Bool = true

    public private(set) var isStoredInMemoryOnly: Bool = false

    public var cloudKitContainerIdentifier: String? {
        cloudKitDatabase.identifier
    }

    public private(set) var cloudKitDatabase: ModelConfiguration.CloudKitDatabase = .automatic

    public var groupAppContainerIdentifier: String? {
        groupContainer.identifier
    }

    public private(set) var groupContainer: ModelConfiguration.GroupContainer = .automatic

    public var schema: Schema? = nil

    public struct GroupContainer: Sendable {
        internal let identifier: String?
        public static var automatic: ModelConfiguration.GroupContainer {
            Self(identifier: nil)
        }

        public static var none: ModelConfiguration.GroupContainer {
            Self(identifier: nil)
        }

        public static func identifier(_ groupName: String) -> ModelConfiguration.GroupContainer {
            Self(identifier: groupName)
        }
    }

    public struct CloudKitDatabase: Sendable {
        internal let identifier: String?
        public static var automatic: ModelConfiguration.CloudKitDatabase {
            Self(identifier: nil)
        }

        public static var none: ModelConfiguration.CloudKitDatabase {
            Self(identifier: nil)
        }

        public static func `private`(_ privateDBName: String) -> ModelConfiguration.CloudKitDatabase {
            Self(identifier: privateDBName)
        }
    }
}

public class ModelContainer: Equatable, @unchecked Sendable {
    internal let storeID = UUID().uuidString
    internal var nextIdentifier: UInt64 = 0
    internal let lock = NSRecursiveLock()
    internal private(set) var records: [MemoryRecord] = []
    private var recordIndices: [UUID: Int] = [:]
    internal var deletedRecords: [UUID: MemoryRecord] = [:]

    internal func savepoint() -> () -> Void {
        { [records, recordIndices, deletedRecords, nextIdentifier] in
            self.records = records
            self.recordIndices = recordIndices
            self.deletedRecords = deletedRecords
            self.nextIdentifier = nextIdentifier
        }
    }

    internal func record(token: UUID) -> MemoryRecord? {
        recordIndices[token].map { records[$0] }
    }

    internal func record(for identifier: PersistentIdentifier) -> MemoryRecord? {
        guard let record = record(token: identifier.token), record.identifier == identifier else { return nil }
        return record
    }

    internal func storeRecord(_ record: MemoryRecord) {
        let token = record.identifier.token
        if let index = recordIndices[token] {
            records[index] = record
        } else {
            recordIndices[token] = records.count
            records.append(record)
        }
    }

    internal func removeRecords(_ identifiers: Set<PersistentIdentifier>) {
        guard !identifiers.isEmpty else { return }
        records.removeAll { identifiers.contains($0.identifier) }
        recordIndices = Dictionary(uniqueKeysWithValues: records.enumerated().map {
            ($0.element.identifier.token, $0.offset)
        })
    }

    public init(
        for givenSchema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
        configurations: [ModelConfiguration]
    ) throws {
        guard migrationPlan == nil, !configurations.isEmpty, configurations.allSatisfy(\.isStoredInMemoryOnly) else { nashiUnimplemented("ModelContainer.init(for:migrationPlan:configurations:)") }
        guard configurations.allSatisfy(\.allowsSave) else { throw SwiftDataError.loadIssueModelContainer }
        for entity in givenSchema.entities {
            for relation in entity.relationships {
                guard (relation.minimumModelCount ?? 0) == 0, (relation.maximumModelCount ?? 0) == 0 else {
                    nashiUnimplemented("ModelContainer.init(for:migrationPlan:configurations:)")
                }
            }
        }
        self.schema = givenSchema
        self.configurations = Set(configurations)
        self.migrationPlan = migrationPlan
    }

    public convenience init(for givenSchema: Schema, configurations: [any DataStoreConfiguration]) throws {
        guard let configs = configurations as? [ModelConfiguration] else { nashiUnimplemented("ModelContainer.init(for:configurations:)") }
        try self.init(for: givenSchema, migrationPlan: nil, configurations: configs)
    }

    public var configurations: Set<ModelConfiguration> = []

    @MainActor public private(set) lazy var mainContext: ModelContext = {
        let context = ModelContext(self)
        context.autosaveEnabled = true
        return context
    }()

    public static func == (lhs: ModelContainer, rhs: ModelContainer) -> Bool {
        lhs === rhs
    }

    public convenience init(
        for forTypes: any PersistentModel.Type...,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
        configurations: ModelConfiguration...
    ) throws {
        try self.init(for: Schema(forTypes), migrationPlan: migrationPlan, configurations: configurations)
    }

    public convenience init(
        for givenSchema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil,
        configurations: ModelConfiguration...
    ) throws {
        try self.init(for: givenSchema, migrationPlan: migrationPlan, configurations: configurations)
    }

    public convenience init(
        for forTypes: any PersistentModel.Type...,
        configurations: any DataStoreConfiguration...
    ) throws {
        guard let configs = configurations as? [ModelConfiguration] else { nashiUnimplemented("ModelContainer.init(for:configurations:)") }
        try self.init(for: Schema(forTypes), migrationPlan: nil, configurations: configs)
    }

    public private(set) var schema: Schema = Schema()

    public let migrationPlan: (any SchemaMigrationPlan.Type)?

    public func deleteAllData() {
        nashiUnimplemented("ModelContainer.deleteAllData()")
    }

    public func erase() throws {
        nashiUnimplemented("ModelContainer.erase()")
    }
}

public struct SwiftDataError: Error, Hashable, Sendable {
    private let code: String
    private init(_ code: String) { self.code = code }
    public static func == (lhs: SwiftDataError, rhs: SwiftDataError) -> Bool {
        lhs.code == rhs.code
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(code)
    }

    public static var includePendingChangesWithBatchSize: SwiftDataError {
        Self("includePendingChangesWithBatchSize")
    }

    public static var sortingPendingChangesWithIdentifiers: SwiftDataError {
        Self("sortingPendingChangesWithIdentifiers")
    }

    public static var unsupportedKeyPath: SwiftDataError {
        Self("unsupportedKeyPath")
    }

    public static var unsupportedPredicate: SwiftDataError {
        Self("unsupportedPredicate")
    }

    public static var unsupportedSortDescriptor: SwiftDataError {
        Self("unsupportedSortDescriptor")
    }

    public static var historyTokenExpired: SwiftDataError {
        Self("historyTokenExpired")
    }

    public static var invalidTransactionFetchRequest: SwiftDataError {
        Self("invalidTransactionFetchRequest")
    }

    public static var configurationFileNameContainsInvalidCharacters: SwiftDataError {
        Self("configurationFileNameContainsInvalidCharacters")
    }

    public static var configurationFileNameTooLong: SwiftDataError {
        Self("configurationFileNameTooLong")
    }

    public static var configurationSchemaNotFoundInContainerSchema: SwiftDataError {
        Self("configurationSchemaNotFoundInContainerSchema")
    }

    public static var duplicateConfiguration: SwiftDataError {
        Self("duplicateConfiguration")
    }

    public static var loadIssueModelContainer: SwiftDataError {
        Self("loadIssueModelContainer")
    }

    public static var modelValidationFailure: SwiftDataError {
        Self("modelValidationFailure")
    }

    public static var missingModelContext: SwiftDataError {
        Self("missingModelContext")
    }

    public static var backwardMigration: SwiftDataError {
        Self("backwardMigration")
    }

    public static var unknownSchema: SwiftDataError {
        Self("unknownSchema")
    }

    public static func ~= (lhs: SwiftDataError, rhs: any Error) -> Bool {
        lhs == (rhs as? SwiftDataError)
    }
}
