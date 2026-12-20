// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_EmptyView_body(_ r: Recorder) {
    let reference: @MainActor (EmptyView) -> Void = { value in
        @MainActor
        func read<V: View>(_ view: V) { _ = view.body }
        read(value)
    }
    _ = reference
    r.record("compiles", true)
}
