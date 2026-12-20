// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Preview_ViewTraits(_ r: Recorder) {
    _ = Preview.ViewTraits.self
    r.record("compiles", true)
}
