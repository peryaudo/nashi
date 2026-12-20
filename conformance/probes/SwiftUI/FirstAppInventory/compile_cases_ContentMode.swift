// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_cases_ContentMode(_ r: Recorder) {
    let reference = { (value: ContentMode) in
        switch value {
        case .fill: break
        case .fit: break
        @unknown default: break
        }
    }
    _ = reference
    r.record("compiles", true)
}
