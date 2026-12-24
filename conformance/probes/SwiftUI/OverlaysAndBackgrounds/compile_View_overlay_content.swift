// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_OverlaysAndBackgrounds_compile_View_overlay_content(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ value: V) {}
        require(Text("A").overlay { Text("B") })
        require(Text("A").overlay(alignment: .topLeading) { Text("B"); Color.red })
    }
    _ = reference
    r.record("compiles", true)
}
