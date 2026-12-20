// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: NavigationLink<Text, Text>) {
    _ = value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_NavigationLink(_ r: Recorder) {
    let read: (NavigationLink<Text, Text>) -> Void = reference
    _ = read
    r.record("compiles", true)
}
