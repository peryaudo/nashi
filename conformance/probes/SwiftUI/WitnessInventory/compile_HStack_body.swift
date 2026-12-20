// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_HStack_body(_ r: Recorder) {
    func check<C: View>(_ type: HStack<C>.Type) {
        let reference: @MainActor (HStack<C>) -> Void = { value in
            @MainActor
            func read<V: View>(_ view: V) { _ = view.body }
            read(value)
        }
        _ = reference
    }
    check(HStack<Text>.self)
    r.record("compiles", true)
}
