// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_NavigationLink_body(_ r: Recorder) {
    func check<L: View, D: View>(_ type: NavigationLink<L, D>.Type) {
        let reference: @MainActor (NavigationLink<L, D>) -> NavigationLink<L, D>.Body = { $0.body }
        _ = reference
    }
    check(NavigationLink<Text, Text>.self)
    r.record("compiles", true)
}
