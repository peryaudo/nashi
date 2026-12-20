// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_VStack_body(_ r: Recorder) {
    func check<C: View>(_ type: VStack<C>.Type) {
        let reference: @MainActor (VStack<C>) -> Void = { value in
            @MainActor
            func read<V: View>(_ view: V) { _ = view.body }
            read(value)
        }
        _ = reference
    }
    check(VStack<Text>.self)
    r.record("compiles", true)
}
