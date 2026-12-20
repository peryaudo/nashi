// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_EdgeInsets_init(_ r: Recorder) {
    let reference = {
        let _: EdgeInsets = EdgeInsets()
    }
    _ = reference
    r.record("compiles", true)
}
