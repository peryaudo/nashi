// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_fill(_ r: Recorder) {
    let reference = { (rectangle: SwiftUI.Rectangle) in rectangle.fill(SwiftUI.Color.red) }
    _ = reference
    r.record("compiles", true)
}
