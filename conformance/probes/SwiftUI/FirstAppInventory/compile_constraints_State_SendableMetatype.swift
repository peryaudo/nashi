// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_constraints_State_SendableMetatype(_ r: Recorder) {
    func accepts<T>(_ type: T.Type) -> Bool { false }
    func accepts<T: SendableMetatype>(_ type: T.Type) -> Bool { true }

    final class NonSendableReference {
        var value = 0
    }

    func unconstrained<V>(_ type: V.Type) -> Bool {
        accepts(State<V>.self)
    }
    func sendable<V: Sendable>(_ type: V.Type) -> Bool {
        accepts(State<V>.self)
    }
    func sendableMetatype<V: SendableMetatype>(_ type: V.Type) -> Bool {
        accepts(State<V>.self)
    }

    r.record("unconstrained", unconstrained(Int.self))
    r.record("sendable", sendable(Int.self))
    r.record("sendableMetatype", sendableMetatype(Int.self))
    r.record("integer", accepts(State<Int>.self))
    r.record("nonSendableReference", accepts(State<NonSendableReference>.self))
}
