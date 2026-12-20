// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_ProgressView_body(_ r: Recorder) {
    func check<L: View, C: View>(_ type: ProgressView<L, C>.Type) {
        let reference: @MainActor (ProgressView<L, C>) -> ProgressView<L, C>.Body = { $0.body }
        _ = reference
    }
    check(ProgressView<Text, Text>.self)
    r.record("compiles", true)
}
