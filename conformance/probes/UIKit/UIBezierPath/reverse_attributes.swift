// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_reverse_attributes(_ r: Recorder) {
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
    p.move(to: CGPoint(x: 10, y: 20))
    p.addCurve(to: CGPoint(x: 40, y: 50), controlPoint1: CGPoint(x: -20, y: 80), controlPoint2: CGPoint(x: 90, y: -30))
    p.addQuadCurve(to: CGPoint(x: 80, y: 20), controlPoint: CGPoint(x: 60, y: 100))
    p.lineWidth = 7
    p.lineCapStyle = .round
    p.lineJoinStyle = .bevel
    p.miterLimit = 4
    p.flatness = 0.25
    p.usesEvenOddFillRule = true
    p.setLineDash([5, 2, 3], count: 3, phase: 2)
    r.record("attributes", attributes(p.reversing()))
}
