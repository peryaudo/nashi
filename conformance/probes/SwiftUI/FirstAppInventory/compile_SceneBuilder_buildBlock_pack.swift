// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_SceneBuilder_buildBlock_pack(_ r: Recorder) {
    let reference = {
        func require<S: Scene>(_ value: S) {}
        require(SceneBuilder.buildBlock(WindowGroup { Text("A") }, WindowGroup { Text("B") }))
    }
    _ = reference
    r.record("compiles", true)
}
