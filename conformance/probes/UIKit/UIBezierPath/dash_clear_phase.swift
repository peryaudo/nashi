// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIBezierPath_dash_clear_phase(_ r: Recorder) {
    let p = UIBezierPath()
    p.setLineDash([5, 2], count: 2, phase: 2)
    p.setLineDash(nil, count: 0, phase: 4)
    var count = 2
    var phase: CGFloat = -99
    var pattern = [CGFloat](repeating: -99, count: 8)
    p.getLineDash(&pattern, count: &count, phase: &phase)
    r.record("count", count)
    r.record("phase", Double(phase))
    r.record("buffer", pattern.map { Double($0) })
}
