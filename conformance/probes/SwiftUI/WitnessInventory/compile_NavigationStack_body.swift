// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_NavigationStack_body(_ r: Recorder) {
    func check<D, R: View>(_ type: NavigationStack<D, R>.Type) {
        let reference: @MainActor (NavigationStack<D, R>) -> NavigationStack<D, R>.Body = { $0.body }
        _ = reference
    }
    check(NavigationStack<NavigationPath, Text>.self)
    r.record("compiles", true)
}
