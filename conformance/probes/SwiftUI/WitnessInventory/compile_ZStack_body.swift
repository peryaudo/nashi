// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_ZStack_body(_ r: Recorder) {
    func check<C: View>(_ type: ZStack<C>.Type) {
        let reference: @MainActor (ZStack<C>) -> ZStack<C>.Body = { $0.body }
        _ = reference
    }
    check(ZStack<Text>.self)
    r.record("compiles", true)
}
