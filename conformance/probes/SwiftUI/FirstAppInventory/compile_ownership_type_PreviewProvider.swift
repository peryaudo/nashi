// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_PreviewProvider(_ r: Recorder) {
    _ = (any SwiftUI.PreviewProvider).self
    r.record("compiles", true)
}
