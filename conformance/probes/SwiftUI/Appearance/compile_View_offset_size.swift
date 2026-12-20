// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_Appearance_compile_View_offset_size(_ r: Recorder) {
    let reference = { (view: Text, size: CGSize) in view.offset(size) }
    _ = reference
    r.record("compiles", true)
}
