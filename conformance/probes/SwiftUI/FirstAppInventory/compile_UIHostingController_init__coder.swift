// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_UIHostingController_init__coder(_ r: Recorder) {
    let reference = { (coder: NSCoder) -> UIHostingController<Text>? in
        UIHostingController<Text>(coder: coder)
    }
    _ = reference
    r.record("compiles", true)
}
