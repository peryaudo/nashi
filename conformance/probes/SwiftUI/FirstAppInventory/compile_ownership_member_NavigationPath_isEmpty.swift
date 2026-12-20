// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_NavigationPath_isEmpty(_ r: Recorder) {
    let reference: (SwiftUI.NavigationPath) -> Bool = { $0.isEmpty }
    _ = reference
    r.record("compiles", true)
}
