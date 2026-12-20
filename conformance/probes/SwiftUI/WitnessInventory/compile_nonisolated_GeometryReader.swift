// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
private func reference<V: View>(_ value: V) {
    _ = value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_GeometryReader(_ r: Recorder) {
    let read: @MainActor (GeometryReader<Text>) -> Void = { reference($0) }
    _ = read
    r.record("compiles", true)
}
