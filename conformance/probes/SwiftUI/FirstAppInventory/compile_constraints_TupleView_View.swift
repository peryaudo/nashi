// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_constraints_TupleView_View(_ r: Recorder) {
    func accepts<T>(_ type: T.Type) -> Bool { false }
    func accepts<T: View>(_ type: T.Type) -> Bool { true }

    func unconstrained<T>(_ type: T.Type) -> Bool {
        accepts(TupleView<T>.self)
    }

    r.record("unconstrained", unconstrained(Int.self))
    r.record("integer", accepts(TupleView<Int>.self))
    r.record("tuple", accepts(TupleView<(Text, Text)>.self))
}
