// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: NavigationStack<NavigationPath, Text>) -> NavigationStack<NavigationPath, Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_NavigationStack(_ r: Recorder) {
    let read: (NavigationStack<NavigationPath, Text>) -> NavigationStack<NavigationPath, Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
