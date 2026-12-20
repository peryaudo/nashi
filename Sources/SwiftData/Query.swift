// SPDX-License-Identifier: Apache-2.0
// Spec: docs/spec/SwiftData/Query.md.
import Foundation
import SwiftUI
internal import NashiRuntime

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query() = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@MainActor @preconcurrency @propertyWrapper public struct Query<Element, Result> where Element: PersistentModel {
    private var mounted: QueryMount<Element>
    private let empty: Result

    public init(filter: Predicate<Element>? = nil, sort descriptors: [SortDescriptor<Element>] = [],
                transaction: Transaction? = nil) where Result == [Element] {
        if transaction != nil { nashiUnimplemented("Query.init(filter:sort:transaction:)") }
        self.mounted = QueryMount(descriptor: FetchDescriptor(predicate: filter, sortBy: descriptors))
        self.empty = []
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
        if transaction != nil { nashiUnimplemented("Query.init(_:transaction:)") }
        self.mounted = QueryMount(descriptor: descriptor)
        self.empty = []
    }

    public init(_ descriptor: FetchDescriptor<Element>, animation: Animation) where Result == [Element] {
        nashiUnimplemented("Query.init(_:animation:)")
    }

    public init(filter: Predicate<Element>? = nil, sort descriptors: [SortDescriptor<Element>] = [],
                animation: Animation) where Result == [Element] {
        nashiUnimplemented("Query.init(filter:sort:animation:)")
    }

    public init<Value>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value>,
                       order: SortOrder = .forward, animation: Animation)
        where Result == [Element], Value: Comparable {
        nashiUnimplemented("Query.init(filter:sort:order:animation:)")
    }

    public init<Value>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value?>,
                       order: SortOrder = .forward, animation: Animation)
        where Result == [Element], Value: Comparable {
        nashiUnimplemented("Query.init(filter:sort:order:animation:)")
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
            if existing.consumeRefresh() { refresh() }
        } else {
            let replacing = storage != nil
            let mounted = QueryStorage<Element>(context: context, invalidate: invalidate)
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
    static func post(_ context: ModelContext, repeats: Int = 1, committed: Bool = false, updatesOnly: Bool = false) {
        NotificationCenter.default.post(name: notification, object: context,
                                        userInfo: ["repeats": repeats, "committed": committed, "updatesOnly": updatesOnly])
    }
}

private final class QueryStorage<Element: PersistentModel>: ExternalMountStorage, @unchecked Sendable {
    let context: ModelContext?
    var results: [Element] = []
    var error: (any Error)?
    private let lock = NSLock()
    private var refreshes = 0
    private var didFetch = false
    private var observedOrChanged = false
    private var observer: NSObjectProtocol?

    init(context: ModelContext?, invalidate: @escaping @Sendable () -> Void) {
        self.context = context
        observer = NotificationCenter.default.addObserver(forName: QueryChange.notification, object: nil, queue: nil) { [weak self] note in
            guard let self, let source = note.object as? ModelContext, let context = self.context,
                  source.container === context.container,
                  source === context || note.userInfo?["committed"] as? Bool == true else { return }
            let repeats = note.userInfo?["repeats"] as? Int ?? 1
            self.lock.withLock {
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
            let fetched = try context.fetch(descriptor)
            let next = sort?(fetched) ?? fetched
            if didFetch && results.map(ObjectIdentifier.init) != next.map(ObjectIdentifier.init) {
                observedChange()
            }
            didFetch = true
            results = next
            error = nil
        }
        catch { self.error = error }
    }
}

extension View {
    @MainActor @preconcurrency public func modelContainer(_ container: ModelContainer) -> some View {
        environment(\.modelContext, container.mainContext)
    }
}

extension EnvironmentValues {
    public var modelContext: ModelContext {
        get { self[QueryContextKey.self] ?? QueryContextKey.fallback }
        set { self[QueryContextKey.self] = newValue }
    }
}

extension Scene {
    @MainActor @preconcurrency public func modelContainer(_ container: ModelContainer) -> some Scene {
        return nashiUnimplemented("Scene.modelContainer(_:)", returning: WindowGroup<EmptyView>.self)
    }
}

private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}
