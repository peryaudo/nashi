// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_constraints_Optional_View(_ r: Recorder) {
    func accepts<T>(_ type: T.Type) -> Bool { false }
    func accepts<T: View>(_ type: T.Type) -> Bool { true }

    func unconstrained<Wrapped>(_ type: Wrapped.Type) -> Bool {
        accepts(Optional<Wrapped>.self)
    }
    func view<Wrapped: View>(_ type: Wrapped.Type) -> Bool {
        accepts(Optional<Wrapped>.self)
    }

    r.record("unconstrained", unconstrained(Text.self))
    r.record("view", view(Text.self))
    r.record("integer", accepts(Optional<Int>.self))
    r.record("text", accepts(Optional<Text>.self))
}
