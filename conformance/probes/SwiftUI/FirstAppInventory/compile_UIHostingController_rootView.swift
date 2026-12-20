// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_UIHostingController_rootView(_ r: Recorder) {
    let reference = { (controller: UIHostingController<Text>) in
        let _: Text = controller.rootView
        controller.rootView = Text("Updated")
    }
    _ = reference
    r.record("compiles", true)
}
