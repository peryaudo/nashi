// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct Diamond: Shape {
    func path(in rect: CGRect) -> Path { Path(rect) }
}

@MainActor
func probe_SwiftUI_OverlaysAndBackgrounds_compile_View_overlay_shape(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ value: V) {}
        require(Text("A").overlay(Color.red, in: Diamond()))
        require(Text("A").overlay(Color.red, in: Rectangle(), fillStyle: FillStyle(eoFill: true)))
    }
    _ = reference
    r.record("compiles", true)
}
