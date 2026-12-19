// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_resizable(_ r: Recorder) {
    let reference = { (image: SwiftUI.Image) in image.resizable() }
    _ = reference
    r.record("compiles", true)
}
