// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private nonisolated func reference(_ value: Image) -> Image.Body {
    value.body
}

@MainActor
func probe_SwiftUI_WitnessInventory_compile_nonisolated_Image(_ r: Recorder) {
    let read: (Image) -> Image.Body = reference
    _ = read
    r.record("compiles", true)
}
