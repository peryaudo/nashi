// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_compile_stroke_style_members(_ r: Recorder) {
    let reference = {
        var style = StrokeStyle()
        style.lineWidth = 2
        style.lineCap = .round
        style.lineJoin = .bevel
        style.miterLimit = 5
        style.dash = [3, 4]
        style.dashPhase = 1
        let _: CGFloat = style.lineWidth
        let _: CGLineCap = style.lineCap
        let _: CGLineJoin = style.lineJoin
        let _: CGFloat = style.miterLimit
        let _: [CGFloat] = style.dash
        let _: CGFloat = style.dashPhase
    }
    _ = reference
    r.record("compiles", true)
}
