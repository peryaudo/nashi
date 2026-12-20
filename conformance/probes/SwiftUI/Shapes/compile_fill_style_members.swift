// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_compile_fill_style_members(_ r: Recorder) {
    let reference = {
        var style = FillStyle()
        style.isEOFilled = true
        style.isAntialiased = false
        let _: Bool = style.isEOFilled
        let _: Bool = style.isAntialiased
    }
    _ = reference
    r.record("compiles", true)
}
