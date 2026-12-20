// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_buildIf(_ r: Recorder) {
    let reference = {
        let _: Text? = ViewBuilder.buildIf(Optional(Text("One")))
    }
    _ = reference
    r.record("compiles", true)
}
