// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_function_withAnimation(_ r: Recorder) {
    let reference = { SwiftUI.withAnimation(.easeInOut(duration: 0.2)) {} }
    _ = reference
    r.record("compiles", true)
}
