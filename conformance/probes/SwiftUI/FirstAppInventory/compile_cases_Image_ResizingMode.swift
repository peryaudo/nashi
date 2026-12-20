// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_cases_Image_ResizingMode(_ r: Recorder) {
    let reference = { (value: Image.ResizingMode) in
        switch value {
        case .stretch: break
        case .tile: break
        @unknown default: break
        }
    }
    _ = reference
    r.record("compiles", true)
}
