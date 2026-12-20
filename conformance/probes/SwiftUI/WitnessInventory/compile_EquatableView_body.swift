// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_EquatableView_body(_ r: Recorder) {
    func check<C: View & Equatable>(_ type: EquatableView<C>.Type) {
        let reference: @MainActor (EquatableView<C>) -> Void = { value in
            @MainActor
            func read<V: View>(_ view: V) { _ = view.body }
            read(value)
        }
        _ = reference
    }
    check(EquatableView<Text>.self)
    r.record("compiles", true)
}
