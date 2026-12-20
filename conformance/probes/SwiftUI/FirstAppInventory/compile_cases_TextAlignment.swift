// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_cases_TextAlignment(_ r: Recorder) {
    let reference = { (value: TextAlignment) in
        switch value {
        case .leading: break
        case .trailing: break
        case .center: break
        @unknown default: break
        }
    }
    _ = reference
    r.record("compiles", true)
}
