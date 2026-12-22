// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_containment_earlier_lone_move(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 3, y: 4))
    let appended = CGMutablePath()
    appended.move(to: CGPoint(x: 20, y: 20))
    p.addPath(appended)
    p.addRect(CGRect(x: 20, y: 20, width: 10, height: 10))
    let points: [CGPoint] = [CGPoint(x: 3, y: 4), CGPoint(x: 25, y: 25)]
    r.record("winding", points.map { p.contains($0) })
    r.record("evenOdd", points.map { p.contains($0, using: .evenOdd) })
    var types: [Int] = []
    p.applyWithBlock { types.append(Int($0.pointee.type.rawValue)) }
    r.record("types", types)
}
