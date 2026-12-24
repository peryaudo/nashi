// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_OverlaysAndBackgrounds_compile_View_background_default(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ value: V) {}
        require(Text("A").background())
        require(Text("A").background(ignoresSafeAreaEdges: .top))
    }
    _ = reference
    r.record("compiles", true)
}
