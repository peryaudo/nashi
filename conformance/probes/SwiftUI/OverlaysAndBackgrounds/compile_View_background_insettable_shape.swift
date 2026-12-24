// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_OverlaysAndBackgrounds_compile_View_background_insettable_shape(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ value: V) {}
        require(Text("A").background(Color.red, in: Rectangle()))
        require(Text("A").background(Color.red, in: RoundedRectangle(cornerRadius: 4),
                                     fillStyle: FillStyle(eoFill: true)))
    }
    _ = reference
    r.record("compiles", true)
}
