// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_VStack_body(_ r: Recorder) {
    func check<C: View>(_ type: VStack<C>.Type) {
        let reference: @MainActor (VStack<C>) -> VStack<C>.Body = { $0.body }
        _ = reference
    }
    check(VStack<Text>.self)
    r.record("compiles", true)
}
