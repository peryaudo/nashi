// SPDX-License-Identifier: Apache-2.0
// Declaration inventory: docs/spec/SwiftData/FirstAppInventory.md.
import SwiftUI
internal import NashiRuntime

@attached(accessor)
@attached(peer, names: prefixed(`_`))
public macro Query() = #externalMacro(module: "NashiSwiftDataMacros", type: "QueryMacro")

@MainActor @preconcurrency public struct Query<Element, Result> where Element: PersistentModel {}

extension Query: DynamicProperty {}

extension View {
    @MainActor @preconcurrency public func modelContainer(_ container: ModelContainer) -> some View {
        return nashiUnimplemented("View.modelContainer(_:)", returning: EmptyView.self)
    }
}

private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}
