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
func probe_SwiftUI_Shapes_stroke_style_mutation(_ r: Recorder) {
    let initial = StrokeStyle()
    var style = initial
    style.lineWidth = 4
    r.record("width", values(style))
    style.lineCap = .square
    r.record("cap", values(style))
    style.lineJoin = .round
    r.record("join", values(style))
    style.miterLimit = 6
    r.record("miter", values(style))
    style.dash = [1, 4]
    r.record("dash", values(style))
    style.dashPhase = 2
    r.record("phase", values(style))
    r.record("original", values(initial))
}
