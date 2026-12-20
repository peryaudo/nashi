// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Text_compile_bool_interpolation(_ r: Recorder) {
    let reference = {
        let value: Bool = true
        let _: LocalizedStringKey = "value \(value)"
    }
    _ = reference
    r.record("compiles", true)
}
