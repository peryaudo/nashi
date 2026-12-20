// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Controls_compile_circular_style_members(_ r: Recorder) {
    let reference = {
        let _: CircularProgressViewStyle = CircularProgressViewStyle()
        let _: CircularProgressViewStyle = CircularProgressViewStyle(tint: .red)
        _ = ProgressView().progressViewStyle(.circular)
    }
    _ = reference
    r.record("compiles", true)
}
