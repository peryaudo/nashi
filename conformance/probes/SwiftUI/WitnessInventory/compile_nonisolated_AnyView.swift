// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: AnyView) -> AnyView.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_AnyView(_ r: Recorder) {
    let read: (AnyView) -> AnyView.Body = reference
    _ = read
    r.record("compiles", true)
}
