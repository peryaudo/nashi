// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Section_body(_ r: Recorder) {
    func check<P: View, C: View, F: View>(_ type: Section<P, C, F>.Type) {
        let reference: @MainActor (Section<P, C, F>) -> Void = { value in
            @MainActor
            func read<V: View>(_ view: V) { _ = view.body }
            read(value)
        }
        _ = reference
    }
    check(Section<Text, Text, Text>.self)
    r.record("compiles", true)
}
