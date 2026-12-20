// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_List_body(_ r: Recorder) {
    func check<S: Hashable, C: View>(_ type: List<S, C>.Type) {
        let reference: @MainActor (List<S, C>) -> Void = { value in _ = value.body }
        _ = reference
    }
    check(List<Int, Text>.self)
    r.record("compiles", true)
}
