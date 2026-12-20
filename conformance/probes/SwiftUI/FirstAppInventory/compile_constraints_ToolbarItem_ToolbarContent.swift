// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_constraints_ToolbarItem_ToolbarContent(_ r: Recorder) {
    func accepts<T>(_ type: T.Type) -> Bool { false }
    func accepts<T: ToolbarContent>(_ type: T.Type) -> Bool { true }

    func unconstrained<ID>(_ type: ID.Type) -> Bool {
        accepts(ToolbarItem<ID, Text>.self)
    }
    func hashable<ID: Hashable>(_ type: ID.Type) -> Bool {
        accepts(ToolbarItem<ID, Text>.self)
    }

    r.record("unconstrained", unconstrained(Int.self))
    r.record("hashable", hashable(Int.self))
    r.record("integer", accepts(ToolbarItem<Int, Text>.self))
    r.record("void", accepts(ToolbarItem<Void, Text>.self))
}
