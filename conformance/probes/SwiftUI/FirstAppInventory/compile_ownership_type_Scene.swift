// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_Scene(_ r: Recorder) {
    let _: (any SwiftUI.Scene).Type = (any SwiftUI.Scene).self
    r.record("compiles", true)
}
