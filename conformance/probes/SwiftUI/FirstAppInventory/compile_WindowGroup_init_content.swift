// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_WindowGroup_init_content(_ r: Recorder) {
    let reference = {
        let _: WindowGroup<Text> = WindowGroup(content: { Text("Window") })
    }
    _ = reference
    r.record("compiles", true)
}
