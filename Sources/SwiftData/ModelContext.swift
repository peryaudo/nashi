// SPDX-License-Identifier: Apache-2.0
// Declarations: docs/spec/SwiftData/Store.md and api-docs/SwiftData.json.
import Foundation
import Glibc
internal import NashiRuntime

public class ModelContext: Equatable {
    private var registered: [any PersistentModel] = []
    private var loading = Set<PersistentIdentifier>()

    internal func insertModel(_ model: any PersistentModel) {
        let state = model.memory
        guard state.context !== self else { return }
        precondition(state.context == nil)
        state.context = self
        state.dirty = true
        registered.append(model)
        for value in state.values.values {
            for related in referencedModels(value) { insertModel(related) }
        }
    }

    private func detach(_ model: any PersistentModel) {
        registered.removeAll { $0 === model }
        model.memory.context = nil
        model.memory.dirty = false
        model.memory.changedKeys.removeAll()
        model.memory.deleted = false
    }

    private func materialize(_ record: MemoryRecord) -> any PersistentModel {
        let model: any PersistentModel
        if let existing = registered.first(where: { $0.persistentModelID == record.identifier }) {
            if existing.memory.dirty || existing.memory.deleted { return existing }
            model = existing
        } else {
            model = record.instantiate()
            model.memory.context = self
            registered.append(model)
        }
        guard loading.insert(record.identifier).inserted else { return model }
        defer { loading.remove(record.identifier) }
        model.memory.values = resolvedValues(record)
        return model
    }

    private func resolvedValues(_ record: MemoryRecord) -> [AnyKeyPath: Any] {
        var values = record.values
        for (key, value) in record.values {
            guard destination(Swift.type(of: key).valueType) != nil else { continue }
            let related = referencedModels(value).compactMap { source -> (any PersistentModel)? in
                guard let saved = container.records.first(where: { $0.identifier == source.persistentModelID }) else { return nil }
                return materialize(saved)
            }
            if let type = Swift.type(of: key).valueType as? any ModelReference.Type {
                values[key] = type.make(related)
            } else if let first = related.first {
                values[key] = first
            }
        }
        return values
    }

    private func fetchModels<T>(_ descriptor: FetchDescriptor<T>) throws -> [T] {
        try container.lock.withLock {
            let offset = descriptor.fetchOffset ?? 0
            let limit = descriptor.fetchLimit ?? 0
            guard offset >= 0 else {
                // The oracle establishes NSError; its domain and code are unprobed.
                throw NSError(domain: NSPOSIXErrorDomain, code: Int(EINVAL))
            }
            var matches: [(model: T, comparison: T)] = []
            for record in container.records {
                guard record.type == T.self, let model = materialize(record) as? T else { continue }
                if descriptor.includePendingChanges && model.isDeleted { continue }
                let comparison = descriptor.includePendingChanges || (!model.memory.dirty && !model.memory.deleted)
                    ? model : record.instantiate() as! T
                matches.append((model, comparison))
            }
            if descriptor.includePendingChanges {
                matches += insertedModelsArray.compactMap { ($0 as? T).map { ($0, $0) } }
            }
            if let predicate = descriptor.predicate {
                matches = try matches.filter { try predicate.evaluate($0.1) }
            }
            matches.sort { lhs, rhs in
                for descriptor in descriptor.sortBy {
                    let result = descriptor.compare(lhs.1, rhs.1)
                    if result != .orderedSame { return result == .orderedAscending }
                }
                return false
            }
            let window = matches.dropFirst(offset)
            let selected = limit <= 0 ? window : window.prefix(limit)
            // Match and sort on saved values before restoring only the returned models.
            // Keep their registered identity and pending change state.
            if !descriptor.includePendingChanges {
                for (model, comparison) in selected where model !== comparison {
                    if let record = container.records.first(where: { $0.identifier == model.persistentModelID }) {
                        model.memory.values = resolvedValues(record)
                    }
                }
            }
            return selected.map(\.model)
        }
    }

    private func commit() throws {
        try container.lock.withLock {
            for model in insertedModelsArray + changedModelsArray + deletedModelsArray {
                let name = model.persistentModelID.entityName
                let configurations = container.configurations.filter { $0.schema?.entitiesByName[name] != nil || $0.schema == nil }
                guard !configurations.isEmpty, configurations.allSatisfy(\.allowsSave) else {
                    throw SwiftDataError.modelValidationFailure
                }
            }
            for model in deletedModelsArray {
                for (key, value) in model.memory.values {
                    if let type = Swift.type(of: key).valueType as? any ModelReference.Type, type.target != nil,
                       !referencedModels(value).isEmpty {
                        model.memory.write(key, type.make([]), owner: model)
                    }
                }
                container.records.removeAll { $0.identifier == model.persistentModelID }
                detach(model)
            }
            for model in changedModelsArray + insertedModelsArray {
                let state = model.memory
                let unique = type(of: model).schemaMetadata.filter { ($0.metadata as? Schema.Attribute)?.isUnique == true }
                let collision = container.records.firstIndex { record in
                    record.type == type(of: model) && record.identifier != state.identifier && unique.contains { field in
                        guard let a = state.values[field.keypath] as? AnyHashable,
                              let b = record.values[field.keypath] as? AnyHashable else { return false }
                        return a == b
                    }
                }
                if let collision {
                    let record = container.records[collision]
                    let target = materialize(record)
                    if state.identifier.storeIdentifier == nil {
                        target.memory.values = state.values
                    } else {
                        for key in state.changedKeys {
                            target.memory.values[key] = state.values[key]
                        }
                    }
                    target.memory.dirty = false
                    target.memory.changedKeys.removeAll()
                    container.records[collision] = MemoryRecord(target)
                    if state.identifier.storeIdentifier != nil {
                        container.records.removeAll { $0.identifier == state.identifier }
                    }
                    registered.removeAll { $0 === model }
                    state.dirty = false
                    state.changedKeys.removeAll()
                    continue
                }
                if state.identifier.storeIdentifier == nil {
                    state.identifier = PersistentIdentifier(token: state.identifier.token, storeIdentifier: container.storeID, entityName: state.identifier.entityName)
                }
                let record = MemoryRecord(model)
                if let index = container.records.firstIndex(where: { $0.identifier == state.identifier }) {
                    container.records[index] = record
                } else { container.records.append(record) }
                state.dirty = false
                state.changedKeys.removeAll()
            }
        }
    }

    public func fetch<T>(_ descriptor: FetchDescriptor<T>) throws -> [T] where T: PersistentModel {
        try fetchModels(descriptor)
    }

    public func insert<T>(_ model: T) where T: PersistentModel {
        insertModel(model)
    }

    public func transaction(block: () throws -> Void) throws {
        try block()
        try save()
    }

    public static func == (lhs: ModelContext, rhs: ModelContext) -> Bool {
        lhs === rhs
    }

    public init(_ container: ModelContainer) {
        self.container = container
    }

    public func fetch<T>(
        _ descriptor: FetchDescriptor<T>,
        batchSize: Int
    ) throws -> FetchResultsCollection<T> where T: PersistentModel {
        nashiUnimplemented("ModelContext.fetch(_:batchSize:)")
    }

    public func fetchCount<T>(_ descriptor: FetchDescriptor<T>) throws -> Int where T: PersistentModel {
        precondition((descriptor.fetchOffset ?? 0) <= 0 || (descriptor.fetchLimit ?? 0) > 0)
        return try fetchModels(descriptor).count
    }

    public func fetchIdentifiers<T>(_ descriptor: FetchDescriptor<T>) throws -> [PersistentIdentifier] where T: PersistentModel {
        try fetchModels(descriptor).map(\.persistentModelID)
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
        guard let model = lookup(persistentModelID) else {
            nashiUnimplemented("ModelContext.model(for:)")
        }
        return model
    }

    internal func lookup(_ id: PersistentIdentifier) -> (any PersistentModel)? {
        if let model = registered.first(where: { $0.persistentModelID == id }) { return model }
        return container.lock.withLock {
            container.records.first(where: { $0.identifier == id }).map(materialize)
        }
    }

    public func registeredModel<T>(for persistentModelID: PersistentIdentifier) -> T? where T: PersistentModel {
        registered.first { $0.persistentModelID == persistentModelID } as? T
    }

    public func delete<T>(_ model: T) where T: PersistentModel {
        if model.memory.context !== self { return }
        if model.persistentModelID.storeIdentifier == nil { detach(model) } else { model.memory.deleted = true }
    }

    public func delete<T>(
        model: T.Type,
        where predicate: Predicate<T>? = nil,
        includeSubclasses: Bool = true
    ) throws where T: PersistentModel {
        nashiUnimplemented("ModelContext.delete(model:where:includeSubclasses:)")
    }

    public func save() throws {
        try commit()
    }

    public func rollback() {
        container.lock.withLock {
            for model in registered {
                if let record = container.records.first(where: { $0.identifier == model.persistentModelID }) {
                    model.memory.values = resolvedValues(record)
                    model.memory.dirty = false
                    model.memory.changedKeys.removeAll()
                    model.memory.deleted = false
                } else { detach(model) }
            }
        }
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
        registered.filter { $0.persistentModelID.storeIdentifier == nil }
    }

    public var changedModelsArray: [any PersistentModel] {
        registered.filter { $0.persistentModelID.storeIdentifier != nil && $0.memory.dirty && !$0.memory.deleted }
    }

    public var deletedModelsArray: [any PersistentModel] {
        registered.filter { $0.memory.deleted }
    }

    public var hasChanges: Bool {
        !insertedModelsArray.isEmpty || !changedModelsArray.isEmpty || !deletedModelsArray.isEmpty
    }

    public var autosaveEnabled: Bool = false

    public let container: ModelContainer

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
        self.predicate = predicate
        self.sortBy = sortBy
    }

    public static func == (lhs: FetchDescriptor<T>, rhs: FetchDescriptor<T>) -> Bool {
        lhs.predicate == nil && rhs.predicate == nil && lhs.sortBy == rhs.sortBy && lhs.fetchLimit == rhs.fetchLimit && lhs.fetchOffset == rhs.fetchOffset && lhs.includePendingChanges == rhs.includePendingChanges
    }

    public var predicate: Predicate<T>? = nil

    public var sortBy: [SortDescriptor<T>] = []

    public var fetchLimit: Int? = nil

    public var fetchOffset: Int? = 0

    public var includePendingChanges: Bool = true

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


internal struct MemoryRecord {
    let identifier: PersistentIdentifier
    let type: any PersistentModel.Type
    let values: [AnyKeyPath: Any]

    init(_ model: any PersistentModel) {
        identifier = model.persistentModelID
        type = Swift.type(of: model)
        values = model.memory.values.mapValues { value in
            if let number = value as? Double, number == 0 { return Double.zero }
            if let number = value as? Float, number == 0 { return Float.zero }
            return value
        }
    }

    func instantiate() -> any PersistentModel {
        type.instantiateRecord(self)
    }
}
