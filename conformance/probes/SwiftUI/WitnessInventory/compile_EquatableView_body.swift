// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_EquatableView_body(_ r: Recorder) {
    func check<C: View & Equatable>(_ type: EquatableView<C>.Type) {
        let reference: @MainActor (EquatableView<C>) -> EquatableView<C>.Body = { $0.body }
        _ = reference
    }
    check(EquatableView<Text>.self)
    r.record("compiles", true)
}
