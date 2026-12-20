// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_View_background_style(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ value: V) {}
        require(Text("A").background(Color.red))
        require(Text("A").background(Color.red, ignoresSafeAreaEdges: .all))
    }
    _ = reference
    r.record("compiles", true)
}
