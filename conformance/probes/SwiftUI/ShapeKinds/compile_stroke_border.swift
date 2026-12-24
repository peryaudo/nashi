// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_compile_stroke_border(_ r: Recorder) {
    let reference = {
        let _ = Circle().strokeBorder(Color.red, lineWidth: 2, antialiased: false)
        let _ = Circle().strokeBorder(Color.red)
        let _ = Circle().strokeBorder(lineWidth: 2, antialiased: false)
        let _ = Circle().strokeBorder(Color.red, style: StrokeStyle(lineWidth: 2), antialiased: false)
        let _ = Circle().strokeBorder(style: StrokeStyle(lineWidth: 2), antialiased: false)
    }
    _ = reference
    r.record("compiles", true)
}
