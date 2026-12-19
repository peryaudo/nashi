// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_braided_cord(_ r: Recorder) {
    func attributes(_ p: UIBezierPath) -> [String: Any] {
        var count = 0
        var phase: CGFloat = 0
        p.getLineDash(nil, count: &count, phase: &phase)
        var pattern = [CGFloat](repeating: 0, count: count)
        if count > 0 { p.getLineDash(&pattern, count: &count, phase: &phase) }
        return ["width": Double(p.lineWidth), "cap": p.lineCapStyle.rawValue, "join": p.lineJoinStyle.rawValue,
                "miter": Double(p.miterLimit), "flatness": Double(p.flatness), "exactFlatness": p.flatness == 0.6,
                "evenOdd": p.usesEvenOddFillRule, "dash": pattern.map { Double($0) }, "phase": Double(phase)]
    }
    let p = UIBezierPath()
    p.setLineDash([7, 3, 5], count: 3, phase: -4)
    r.record("attributes", attributes(p))
}
