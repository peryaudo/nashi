// SPDX-License-Identifier: Apache-2.0
// Declaration inventory: docs/spec/SwiftData/FirstAppInventory.md.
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

    public var wrappedValue: Result {
        nashiUnimplemented("Query.wrappedValue")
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
