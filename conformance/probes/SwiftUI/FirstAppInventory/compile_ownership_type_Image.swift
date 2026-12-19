// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_type_Image(_ r: Recorder) {
    _ = SwiftUI.Image.self
    r.record("compiles", true)
}
