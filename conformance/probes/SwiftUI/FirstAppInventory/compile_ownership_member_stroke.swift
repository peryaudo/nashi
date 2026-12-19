// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_stroke(_ r: Recorder) {
    let reference = { (rectangle: SwiftUI.Rectangle) in
        rectangle.stroke(SwiftUI.Color.red, style: SwiftUI.StrokeStyle(lineWidth: 1))
    }
    _ = reference
    r.record("compiles", true)
}
