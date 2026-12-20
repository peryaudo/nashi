// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_SceneBuilder_buildExpression(_ r: Recorder) {
    let reference = {
        let _: WindowGroup<Text> = SceneBuilder.buildExpression(WindowGroup { Text("Window") })
    }
    _ = reference
    r.record("compiles", true)
}
