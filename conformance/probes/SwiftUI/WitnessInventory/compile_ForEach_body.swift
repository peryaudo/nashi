// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_ForEach_body(_ r: Recorder) {
    func check<D: RandomAccessCollection, I: Hashable, C: View>(_ type: ForEach<D, I, C>.Type) {
        let reference: @MainActor (ForEach<D, I, C>) -> Void = { value in
            @MainActor
            func read<V: View>(_ view: V) { _ = view.body }
            read(value)
        }
        _ = reference
    }
    check(ForEach<[Int], Int, Text>.self)
    r.record("compiles", true)
}
