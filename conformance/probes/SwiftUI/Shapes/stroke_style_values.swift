// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func values(_ style: StrokeStyle) -> [String: Any] {
    ["width": Double(style.lineWidth), "cap": style.lineCap.rawValue,
     "join": style.lineJoin.rawValue, "miter": Double(style.miterLimit),
     "dash": style.dash.map { Double($0) }, "phase": Double(style.dashPhase)]
}

@MainActor
func probe_SwiftUI_Shapes_stroke_style_values(_ r: Recorder) {
    let initial = StrokeStyle()
    r.record("default", values(initial))
    let custom = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .bevel,
                             miterLimit: 3, dash: [2, 6], dashPhase: 1.5)
    r.record("custom", values(custom))
}
