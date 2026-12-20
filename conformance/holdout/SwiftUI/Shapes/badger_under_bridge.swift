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
func probe_SwiftUI_Shapes_badger_under_bridge(_ r: Recorder) {
    let style = StrokeStyle(lineWidth: 7, lineCap: .square, lineJoin: .round,
                            miterLimit: 5, dash: [3, 8], dashPhase: 2)
    r.record("custom", values(style))
}
