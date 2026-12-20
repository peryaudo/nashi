// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_UIHostingController_init__rootView(_ r: Recorder) {
    let reference = {
        let _: UIHostingController<Text> = UIHostingController(rootView: Text("Root"))
    }
    _ = reference
    r.record("compiles", true)
}
