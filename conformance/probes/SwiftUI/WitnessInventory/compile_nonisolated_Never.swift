// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Never) -> Never.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Never(_ r: Recorder) {
    let read: (Never) -> Never.Body = reference
    _ = read
    r.record("compiles", true)
}
