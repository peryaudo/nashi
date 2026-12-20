// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Text) -> Text.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Text(_ r: Recorder) {
    let read: (Text) -> Text.Body = reference
    _ = read
    r.record("compiles", true)
}
