// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_cases_RoundedCornerStyle(_ r: Recorder) {
    let reference = { (value: RoundedCornerStyle) in
        switch value {
        case .circular: break
        case .continuous: break
        @unknown default: break
        }
    }
    _ = reference
    r.record("compiles", true)
}
