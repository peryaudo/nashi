// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
internal import NashiRuntime

public class ModelContext: Equatable {
    public func fetch<T>(_ descriptor: FetchDescriptor<T>) throws -> [T] where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetch(_:)")
    }

    public func insert<T>(_ model: T) where T: PersistentModel {
        nashiUnimplemented("ModelContext.insert(_:)")
    }

    public func transaction(block: () throws -> Void) throws {
        nashiUnimplemented("ModelContext.transaction(block:)")
    }

    public static func == (lhs: ModelContext, rhs: ModelContext) -> Bool {
        nashiUnimplemented("ModelContext.==(_:_:)")
    }

    public init(_ container: ModelContainer) {
        nashiUnimplemented("ModelContext.init(_:)")
    }

    public func fetch<T>(
        _ descriptor: FetchDescriptor<T>,
        batchSize: Int
    ) throws -> FetchResultsCollection<T> where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetch(_:batchSize:)")
    }

    public func fetchCount<T>(_ descriptor: FetchDescriptor<T>) throws -> Int where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetchCount(_:)")
    }

    public func fetchIdentifiers<T>(_ descriptor: FetchDescriptor<T>) throws -> [PersistentIdentifier] where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetchIdentifiers(_:)")
    }

    public func fetchIdentifiers<T>(
        _ descriptor: FetchDescriptor<T>,
        batchSize: Int
    ) throws -> FetchResultsCollection<PersistentIdentifier> where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetchIdentifiers(_:batchSize:)")
    }

    public func enumerate<T>(
        _ fetch: FetchDescriptor<T>,
        batchSize: Int = 5000,
        allowEscapingMutations: Bool = false,
        block: (T) throws -> Void
    ) throws where T: PersistentModel {
        nashiUnimplemented("ModelContext.enumerate(_:batchSize:allowEscapingMutations:block:)")
    }

    public func model(for persistentModelID: PersistentIdentifier) -> any PersistentModel {
        nashiUnimplemented("ModelContext.model(for:)")
    }

    public func registeredModel<T>(for persistentModelID: PersistentIdentifier) -> T? where T: PersistentModel {
        nashiUnimplemented("ModelContext.registeredModel(for:)")
    }

    public func delete<T>(_ model: T) where T: PersistentModel {
        nashiUnimplemented("ModelContext.delete(_:)")
    }

    public func delete<T>(
        model: T.Type,
        where predicate: Predicate<T>? = nil,
        includeSubclasses: Bool = true
    ) throws where T: PersistentModel {
        nashiUnimplemented("ModelContext.delete(model:where:includeSubclasses:)")
    }

    public func save() throws {
        nashiUnimplemented("ModelContext.save()")
    }

    public func rollback() {
        nashiUnimplemented("ModelContext.rollback()")
    }

    public func processPendingChanges() {
        nashiUnimplemented("ModelContext.processPendingChanges()")
    }

    public func deleteHistory<T>(_ descriptor: HistoryDescriptor<T>) throws where T: HistoryTransaction {
        nashiUnimplemented("ModelContext.deleteHistory(_:)")
    }

    public func fetchHistory<T>(_ descriptor: HistoryDescriptor<T>) throws -> [T] where T: HistoryTransaction {
        nashiUnimplemented("ModelContext.fetchHistory(_:)")
    }

    public var insertedModelsArray: [any PersistentModel] {
        nashiUnimplemented("ModelContext.insertedModelsArray")
    }

    public var changedModelsArray: [any PersistentModel] {
        nashiUnimplemented("ModelContext.changedModelsArray")
    }

    public var deletedModelsArray: [any PersistentModel] {
        nashiUnimplemented("ModelContext.deletedModelsArray")
    }

    public var hasChanges: Bool {
        nashiUnimplemented("ModelContext.hasChanges")
    }

    public var autosaveEnabled: Bool {
        get { nashiUnimplemented("ModelContext.autosaveEnabled") }
        set { nashiUnimplemented("ModelContext.autosaveEnabled") }
    }

    public var container: ModelContainer {
        nashiUnimplemented("ModelContext.container")
    }

    public var undoManager: UndoManager? {
        get { nashiUnimplemented("ModelContext.undoManager") }
        set { nashiUnimplemented("ModelContext.undoManager") }
    }

    public static var willSave: Notification.Name {
        nashiUnimplemented("ModelContext.willSave")
    }

    public static var didSave: Notification.Name {
        nashiUnimplemented("ModelContext.didSave")
    }

    public var debugDescription: String {
        nashiUnimplemented("ModelContext.debugDescription")
    }

    public var author: String? {
        get { nashiUnimplemented("ModelContext.author") }
        set { nashiUnimplemented("ModelContext.author") }
    }

    public var editingState: EditingState {
        get { nashiUnimplemented("ModelContext.editingState") }
        set { nashiUnimplemented("ModelContext.editingState") }
    }
}

public struct FetchDescriptor<T>: Equatable, Sendable where T: PersistentModel {
    public init(predicate: Predicate<T>? = nil, sortBy: [SortDescriptor<T>] = []) {
        nashiUnimplemented("FetchDescriptor.init(predicate:sortBy:)")
    }

    public static func == (lhs: FetchDescriptor<T>, rhs: FetchDescriptor<T>) -> Bool {
        nashiUnimplemented("FetchDescriptor.==(_:_:)")
    }

    public var predicate: Predicate<T>? {
        get { nashiUnimplemented("FetchDescriptor.predicate") }
        set { nashiUnimplemented("FetchDescriptor.predicate") }
    }

    public var sortBy: [SortDescriptor<T>] {
        get { nashiUnimplemented("FetchDescriptor.sortBy") }
        set { nashiUnimplemented("FetchDescriptor.sortBy") }
    }

    public var fetchLimit: Int? {
        get { nashiUnimplemented("FetchDescriptor.fetchLimit") }
        set { nashiUnimplemented("FetchDescriptor.fetchLimit") }
    }

    public var fetchOffset: Int? {
        get { nashiUnimplemented("FetchDescriptor.fetchOffset") }
        set { nashiUnimplemented("FetchDescriptor.fetchOffset") }
    }

    public var includePendingChanges: Bool {
        get { nashiUnimplemented("FetchDescriptor.includePendingChanges") }
        set { nashiUnimplemented("FetchDescriptor.includePendingChanges") }
    }

    public var relationshipKeyPathsForPrefetching: [PartialKeyPath<T>] {
        get { nashiUnimplemented("FetchDescriptor.relationshipKeyPathsForPrefetching") }
        set { nashiUnimplemented("FetchDescriptor.relationshipKeyPathsForPrefetching") }
    }

    public var propertiesToFetch: [PartialKeyPath<T>] {
        get { nashiUnimplemented("FetchDescriptor.propertiesToFetch") }
        set { nashiUnimplemented("FetchDescriptor.propertiesToFetch") }
    }
}

public struct FetchResultsCollection<Element> {}

public struct EditingState: Sendable {}

public protocol HistoryTransaction: Hashable, Identifiable, Sendable {}

public struct HistoryDescriptor<TransactionType> where TransactionType: HistoryTransaction {}
