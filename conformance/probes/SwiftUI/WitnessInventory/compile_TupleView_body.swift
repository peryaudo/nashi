// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_TupleView_body(_ r: Recorder) {
    func check<T>(_ type: TupleView<T>.Type) {
        let reference: @MainActor (TupleView<T>) -> Void = { value in
            @MainActor
            func read<V: View>(_ view: V) { _ = view.body }
            read(value)
        }
        _ = reference
    }
    check(TupleView<(Text, Text)>.self)
    r.record("compiles", true)
}
