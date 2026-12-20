// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_HStack_body(_ r: Recorder) {
    func check<C: View>(_ type: HStack<C>.Type) {
        let reference: @MainActor (HStack<C>) -> HStack<C>.Body = { $0.body }
        _ = reference
    }
    check(HStack<Text>.self)
    r.record("compiles", true)
}
