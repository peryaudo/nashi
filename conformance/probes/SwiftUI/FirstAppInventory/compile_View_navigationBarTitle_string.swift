// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_View_navigationBarTitle_string(_ r: Recorder) {
    let reference = {
        func require<V: View>(_ value: V) {}
        require(Text("A").navigationBarTitle(String("Title")))
    }
    _ = reference
    r.record("compiles", true)
}
