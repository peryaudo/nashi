// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ViewBuilder_buildBlock_pack(_ r: Recorder) {
    let reference = {
        let _: TupleView<(Text, Text)> = ViewBuilder.buildBlock(Text("One"), Text("Two"))
    }
    _ = reference
    r.record("compiles", true)
}
