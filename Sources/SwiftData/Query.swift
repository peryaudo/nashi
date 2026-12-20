// SPDX-License-Identifier: Apache-2.0
// Spec: docs/spec/SwiftData/Query.md.
import Foundation
import SwiftUI
internal import NashiRuntime

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query() = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@MainActor @preconcurrency @propertyWrapper public struct Query<Element, Result> where Element: PersistentModel {
    public init(filter: Predicate<Element>? = nil, sort descriptors: [SortDescriptor<Element>] = [],
                transaction: Transaction? = nil) where Result == [Element] {
        nashiUnimplemented("Query.init(filter:sort:transaction:)")
    }

    public init<Value>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value>,
                       order: SortOrder = .forward, transaction: Transaction? = nil)
        where Result == [Element], Value: Comparable {
        nashiUnimplemented("Query.init(filter:sort:order:transaction:)")
    }

    public init<Value>(filter: Predicate<Element>? = nil, sort keyPath: KeyPath<Element, Value?>,
                       order: SortOrder = .forward, transaction: Transaction? = nil)
        where Result == [Element], Value: Comparable {
        nashiUnimplemented("Query.init(filter:sort:order:transaction:)")
    }

    public init(_ descriptor: FetchDescriptor<Element>, transaction: Transaction? = nil) where Result == [Element] {
        nashiUnimplemented("Query.init(_:transaction:)")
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
        nashiUnimplemented("Query.wrappedValue")
    }

    public var fetchError: (any Error)? {
        nashiUnimplemented("Query.fetchError")
    }

    public var modelContext: ModelContext {
        nashiUnimplemented("Query.modelContext")
    }

    nonisolated public mutating func update() {
        nashiUnimplemented("Query.update()")
    }
}

extension Query: DynamicProperty {}

extension View {
    @MainActor @preconcurrency public func modelContainer(_ container: ModelContainer) -> some View {
        return nashiUnimplemented("View.modelContainer(_:)", returning: EmptyView.self)
    }
}

extension EnvironmentValues {
    public var modelContext: ModelContext {
        get { nashiUnimplemented("EnvironmentValues.modelContext") }
        set { nashiUnimplemented("EnvironmentValues.modelContext") }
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
