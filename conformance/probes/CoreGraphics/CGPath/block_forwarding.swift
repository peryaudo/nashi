// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGPath_block_forwarding(_ r: Recorder) {
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 1, y: 2))
    p.addLine(to: CGPoint(x: 3, y: 4))
    func forward(_ block: (UnsafePointer<CGPathElement>) -> Void) { p.applyWithBlock(block) }
    var points: [CGPoint] = []
    forward { points.append($0.pointee.points[0]) }
    r.record("points", points.map { [Double($0.x), Double($0.y)] })
}
