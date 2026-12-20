// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_buildEither_second(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ first: V, _ second: V) {}
        require(ViewBuilder.buildEither(first: Text("First")), ViewBuilder.buildEither(second: Text("Second")))
    }
    _ = reference
    r.record("compiles", true)
}
