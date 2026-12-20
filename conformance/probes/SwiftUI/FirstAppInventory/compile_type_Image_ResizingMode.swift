// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_Image_ResizingMode(_ r: Recorder) {
    _ = Image.ResizingMode.self
    r.record("compiles", true)
}
