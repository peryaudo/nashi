// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_buildBlock_empty(_ r: Recorder) {
    let reference = {
        let _: EmptyView = ViewBuilder.buildBlock()
    }
    _ = reference
    r.record("compiles", true)
}
