// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_compile_Rectangle_inset_by(_ r: Recorder) {
    let reference: (Rectangle, CGFloat) -> Rectangle.InsetShape = { $0.inset(by: $1) }
    _ = reference
    r.record("compiles", true)
}
