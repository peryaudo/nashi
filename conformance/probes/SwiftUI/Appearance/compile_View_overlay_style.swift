// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Appearance_compile_View_overlay_style(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ value: V) {}
        require(Text("A").overlay(Color.red))
        require(Text("A").overlay(Color.red, ignoresSafeAreaEdges: .all))
    }
    _ = reference
    r.record("compiles", true)
}
