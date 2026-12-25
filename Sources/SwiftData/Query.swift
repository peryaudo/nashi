// SPDX-License-Identifier: Apache-2.0
// Spec: docs/spec/SwiftData/Query.md.
import Foundation
@_spi(NashiImplementation) import SwiftUI
internal import NashiRuntime

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query() = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@MainActor @preconcurrency @propertyWrapper public struct Query<Element, Result> where Element: PersistentModel {
    private var mounted: QueryMount<Element>
    private let empty: Result

    public init(filter: Predicate<Element>? = nil, sort descriptors: [SortDescriptor<Element>] = [],
                transaction: Transaction? = nil) where Result == [Element] {
        self.mounted = QueryMount(descriptor: FetchDescriptor(predicate: filter, sortBy: descriptors))
        self.empty = []
        mounted.transaction = transaction
    }

    public init<Value>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value>,
                       order: SortOrder = .forward, transaction: Transaction? = nil)
        where Result == [Element], Value: Comparable {
        self.init(filter: filter, transaction: transaction)
        mounted.sortResults = { models in
            models.sorted { left, right in
                let lhs = left[keyPath: keyPath], rhs = right[keyPath: keyPath]
                if lhs == rhs { return left.memory.inserted && !right.memory.inserted }
                return order == .forward ? lhs < rhs : rhs < lhs
            }
        }
    }

    public init<Value>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value?>,
                       order: SortOrder = .forward, transaction: Transaction? = nil)
        where Result == [Element], Value: Comparable {
        self.init(filter: filter, transaction: transaction)
        mounted.sortResults = { models in
            models.sorted { left, right in
                let lhs = left[keyPath: keyPath], rhs = right[keyPath: keyPath]
                switch (lhs, rhs) {
                case (nil, nil): return left.memory.inserted && !right.memory.inserted
                case (nil, _): return order == .forward
                case (_, nil): return order == .reverse
                case let (lhs?, rhs?):
                    if lhs == rhs { return left.memory.inserted && !right.memory.inserted }
                    return order == .forward ? lhs < rhs : rhs < lhs
                }
            }
        }
    }

    public init(_ descriptor: FetchDescriptor<Element>, transaction: Transaction? = nil) where Result == [Element] {
        self.mounted = QueryMount(descriptor: descriptor)
        self.empty = []
        mounted.transaction = transaction
    }

    public init(_ descriptor: FetchDescriptor<Element>, animation: Animation) where Result == [Element] {
        self.init(descriptor, transaction: Transaction(animation: animation))
    }

    public init(filter: Predicate<Element>? = nil, sort descriptors: [SortDescriptor<Element>] = [],
                animation: Animation) where Result == [Element] {
        self.init(filter: filter, sort: descriptors, transaction: Transaction(animation: animation))
    }

    public init<Value>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value>,
                       order: SortOrder = .forward, animation: Animation)
        where Result == [Element], Value: Comparable {
        self.init(filter: filter, sort: keyPath, order: order, transaction: Transaction(animation: animation))
    }

    public init<Value>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value?>,
                       order: SortOrder = .forward, animation: Animation)
        where Result == [Element], Value: Comparable {
        self.init(filter: filter, sort: keyPath, order: order, transaction: Transaction(animation: animation))
    }

    public var wrappedValue: Result {
        (mounted.storage?.results as? Result) ?? empty
    }

    public var fetchError: (any Error)? {
        mounted.storage?.error
    }

    public var modelContext: ModelContext {
        guard let context = mounted.storage?.context else { nashiUnimplemented("Query.modelContext") }
        return context
    }

    nonisolated public mutating func update() {
        MainActor.assumeIsolated { mounted.storage?.fetch(mounted.descriptor, sort: mounted.sortResults) }
    }
}

extension Query: DynamicProperty {}

@MainActor private struct QueryMount<Element: PersistentModel>: DynamicProperty, ExternalMountProperty {
    nonisolated private let identity = UUID()
    let descriptor: FetchDescriptor<Element>
    var storage: QueryStorage<Element>?
    var sortResults: (([Element]) -> [Element])?
    var transaction: Transaction?

    init(descriptor: FetchDescriptor<Element>) {
        self.descriptor = descriptor
    }

    nonisolated func sameInput(as other: Any) -> Bool {
        (other as? Self)?.identity == identity
    }

    mutating func mount(environment: Any, storage: inout Any?, initialRender: Bool,
                               invalidate: @escaping @Sendable () -> Void, refresh: () -> Void) {
        let context = (environment as! EnvironmentValues).modelContext
        if let existing = storage as? QueryStorage<Element>, existing.context === context {
            self.storage = existing
            existing.changeTransaction = transaction
            if existing.consumeRefresh() { refresh() }
        } else {
            let replacing = storage != nil
            let mounted = QueryStorage<Element>(context: context, invalidate: invalidate)
            mounted.changeTransaction = transaction
            self.storage = mounted
            storage = mounted
            if replacing {
                refresh()
            } else if initialRender && context.hasChanges {
                // Pending data is visible on the initial layout, followed by a change turn.
                RunLoop.main.perform { invalidate() }
            }
        }
    }
}

private enum QueryContextKey: EnvironmentKey {
    static var defaultValue: ModelContext? { nil }
    nonisolated(unsafe) static let fallback: ModelContext = {
        let container = try! ModelContainer(for: Schema(), configurations: [ModelConfiguration(isStoredInMemoryOnly: true)])
        let context = ModelContext(container)
        context.autosaveEnabled = true
        return context
    }()
}

internal enum QueryChange {
    static let notification = Notification.Name("NashiSwiftData.QueryChange")
    static func post(_ context: ModelContext, repeats: Int = 1, deleted: Set<UUID> = [], committed: Bool = false,
                     updatesOnly: Bool = false) {
        deliveringExternalChangesTogether {
            NotificationCenter.default.post(name: notification, object: context,
                                            userInfo: ["repeats": repeats, "deleted": deleted, "committed": committed,
                                                       "updatesOnly": updatesOnly])
        }
    }
}

private final class QueryStorage<Element: PersistentModel>: ExternalMountStorage, TransactionalMountStorage, @unchecked Sendable {
    let context: ModelContext?
    @MainActor var changeTransaction: Transaction?
    var results: [Element] = []
    var error: (any Error)?
    private let lock = NSLock()
    private var refreshes = 0
    private var fetched: Set<UUID> = []
    private var didFetch = false
    private var observedOrChanged = false
    private var observer: NSObjectProtocol?

    init(context: ModelContext?, invalidate: @escaping @Sendable () -> Void) {
        self.context = context
        observer = NotificationCenter.default.addObserver(forName: QueryChange.notification, object: nil, queue: nil) { [weak self] note in
            guard let self, let source = note.object as? ModelContext, let context = self.context,
                  source.container === context.container,
                  source === context || note.userInfo?["committed"] as? Bool == true else { return }
            var repeats = note.userInfo?["repeats"] as? Int ?? 1
            let deleted = note.userInfo?["deleted"] as? Set<UUID> ?? []
            self.lock.withLock {
                // A save that deletes adds the second evaluation only if a fetched model survives it
                // (Query/delete_visible, ContainersAndQueries/animation_query_delete).
                if !deleted.isEmpty && self.fetched.isSubset(of: deleted) { repeats = 1 }
                let unreadUpdate = source === context && note.userInfo?["updatesOnly"] as? Bool == true && !self.observedOrChanged
                self.refreshes = max(self.refreshes, unreadUpdate ? 0 : repeats - 1)
                if note.userInfo?["committed"] as? Bool == true { self.observedOrChanged = false }
            }
            invalidate()
        }
    }

    deinit { if let observer { NotificationCenter.default.removeObserver(observer) } }

    func observedChange() { lock.withLock { observedOrChanged = true } }

    func consumeRefresh() -> Bool {
        lock.withLock {
            guard refreshes > 0 else { return false }
            refreshes -= 1
            return true
        }
    }

    func fetch(_ descriptor: FetchDescriptor<Element>, sort: (([Element]) -> [Element])?) {
        guard let context else { return }
        do {
            let matches = try context.fetch(descriptor)
            let next = sort?(matches) ?? matches
            if didFetch && results.map(ObjectIdentifier.init) != next.map(ObjectIdentifier.init) {
                observedChange()
            }
            didFetch = true
            results = next
            lock.withLock { self.fetched = Set(next.map(\.persistentModelID.token)) }
            error = nil
        }
        catch { self.error = error }
    }
}

extension EnvironmentValues {
    public var modelContext: ModelContext {
        get { self[QueryContextKey.self] ?? QueryContextKey.fallback }
        set { self[QueryContextKey.self] = newValue }
    }
}
