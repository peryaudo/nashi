// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Section_body(_ r: Recorder) {
    func check<P: View, C: View, F: View>(_ type: Section<P, C, F>.Type) {
        let reference: @MainActor (Section<P, C, F>) -> Section<P, C, F>.Body = { $0.body }
        _ = reference
    }
    check(Section<Text, Text, Text>.self)
    r.record("compiles", true)
}
