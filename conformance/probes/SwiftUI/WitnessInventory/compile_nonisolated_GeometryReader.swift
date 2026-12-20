// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: GeometryReader<Text>) -> GeometryReader<Text>.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_GeometryReader(_ r: Recorder) {
    let read: (GeometryReader<Text>) -> GeometryReader<Text>.Body = reference
    _ = read
    r.record("compiles", true)
}
