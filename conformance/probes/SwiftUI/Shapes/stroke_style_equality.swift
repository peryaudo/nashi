// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Shapes_stroke_style_equality(_ r: Recorder) {
    let original = StrokeStyle()
    let variants = [StrokeStyle(lineWidth: 2), StrokeStyle(lineCap: .round),
        StrokeStyle(lineJoin: .bevel), StrokeStyle(miterLimit: 2),
        StrokeStyle(dash: [2, 3]), StrokeStyle(dashPhase: 2), StrokeStyle()]
    r.record("equal", variants.map { $0 == original })
}
