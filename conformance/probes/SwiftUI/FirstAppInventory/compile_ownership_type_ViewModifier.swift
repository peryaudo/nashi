// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_ViewModifier(_ r: Recorder) {
    let _: (any SwiftUI.ViewModifier).Type = (any SwiftUI.ViewModifier).self
    r.record("compiles", true)
}
