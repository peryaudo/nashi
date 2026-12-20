// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Spacer) -> Spacer.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Spacer(_ r: Recorder) {
    let read: (Spacer) -> Spacer.Body = reference
    _ = read
    r.record("compiles", true)
}
