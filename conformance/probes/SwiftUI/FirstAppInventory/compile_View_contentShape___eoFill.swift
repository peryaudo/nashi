// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_View_contentShape___eoFill(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ value: V) {}
        require(Text("A").contentShape(Rectangle()))
        require(Text("A").contentShape(Rectangle(), eoFill: true))
    }
    _ = reference
    r.record("compiles", true)
}
